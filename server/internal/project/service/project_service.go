package service

import (
	"context"
	"sort"

	"github.com/google/uuid"

	db "server/internal/platform/db/generated"
	"server/internal/project/model"
	"server/internal/project/projecterr"
	prepo "server/internal/project/repository"
)

// ProjectService handles the project lifecycle: create, view, update, soft
// delete, and the members of each project.
type ProjectService struct {
	repo prepo.ProjectRepository
}

// CreateProject creates a project owned by userID. The owner is not added as
// a member row: ownership is recorded by owner_id and membership is implied.
func (service *ProjectService) CreateProject(ctx context.Context, userID uuid.UUID, input model.CreateProjectInput) (model.Project, error) {
	name := trim(input.Name)
	if name == "" || len(name) > 255 {
		return model.Project{}, projecterr.ErrInvalidProjectName
	}

	project, err := service.repo.CreateProject(ctx, userID, name, input.Summary)
	if err != nil {
		return model.Project{}, err
	}
	return toModelProject(project), nil
}

// GetProject returns a project the caller owns or is a member of.
func (service *ProjectService) GetProject(ctx context.Context, userID, projectID uuid.UUID) (model.Project, error) {
	project, err := loadVisibleProject(ctx, service.repo, userID, projectID)
	if err != nil {
		return model.Project{}, err
	}
	return service.withMemberCount(ctx, project)
}

// ListProjects returns every project the caller owns or is a member of, with
// deleted ones filtered out by the query. Projects are ordered by most recent
// activity, the same clock the rail uses, and carry their open-task count.
func (service *ProjectService) ListProjects(ctx context.Context, userID uuid.UUID) ([]model.Project, error) {
	projects, err := service.repo.ListProjectsForUser(ctx, userID)
	if err != nil {
		return nil, err
	}
	out := make([]model.Project, 0, len(projects))
	if len(projects) > 0 {
		ids := make([]uuid.UUID, 0, len(projects))
		for _, project := range projects {
			ids = append(ids, project.ID)
		}
		counts, err := service.repo.CountOpenTasksForProjects(ctx, ids)
		if err != nil {
			return nil, err
		}
		memberCounts, err := service.repo.CountProjectMembersForProjects(ctx, ids)
		if err != nil {
			return nil, err
		}
		for _, project := range projects {
			mapped := toModelProject(project)
			mapped.OpenTaskCount = counts[project.ID]
			mapped.MemberCount = max(1, memberCounts[project.ID])
			out = append(out, mapped)
		}
	}

	sort.SliceStable(out, func(i, j int) bool {
		return out[i].LastActivityAt.After(out[j].LastActivityAt)
	})
	return out, nil
}

// UpdateProject applies a partial update. Owner-only: members cannot change
// the project itself.
func (service *ProjectService) UpdateProject(ctx context.Context, userID, projectID uuid.UUID, input model.UpdateProjectInput) (model.Project, error) {
	project, err := loadOwnedProject(ctx, service.repo, userID, projectID)
	if err != nil {
		return model.Project{}, err
	}

	if input.Status != nil && !contains(model.ProjectStatuses, *input.Status) {
		return model.Project{}, projecterr.ErrInvalidProjectStatus
	}

	updated, err := service.repo.UpdateProject(
		ctx,
		project.ID,
		input.Name,
		input.Summary,
		input.Status,
		[]byte(input.Metadata),
	)
	if err != nil {
		return model.Project{}, err
	}
	return service.withMemberCount(ctx, updated)
}

// ListArchivedProjects returns the owner's archived, non-deleted projects.
func (service *ProjectService) ListArchivedProjects(ctx context.Context, userID uuid.UUID) ([]model.Project, error) {
	projects, err := service.repo.ListArchivedProjectsForOwner(ctx, userID)
	if err != nil {
		return nil, err
	}
	out := make([]model.Project, 0, len(projects))
	if len(projects) == 0 {
		return out, nil
	}

	ids := make([]uuid.UUID, 0, len(projects))
	for _, project := range projects {
		ids = append(ids, project.ID)
	}
	memberCounts, err := service.repo.CountProjectMembersForProjects(ctx, ids)
	if err != nil {
		return nil, err
	}
	for _, project := range projects {
		mapped := toModelProject(project)
		mapped.MemberCount = max(1, memberCounts[project.ID])
		out = append(out, mapped)
	}
	return out, nil
}

// ArchiveProject hides a project from all live lists. Owner-only.
func (service *ProjectService) ArchiveProject(ctx context.Context, userID, projectID uuid.UUID) (model.Project, error) {
	if _, err := loadOwnedProject(ctx, service.repo, userID, projectID); err != nil {
		return model.Project{}, err
	}
	project, err := service.repo.ArchiveProject(ctx, projectID, userID)
	if err != nil {
		return model.Project{}, err
	}
	return service.withMemberCount(ctx, project)
}

// RestoreProject returns an archived project to the live lists. Owner-only.
func (service *ProjectService) RestoreProject(ctx context.Context, userID, projectID uuid.UUID) (model.Project, error) {
	if _, err := loadOwnedProject(ctx, service.repo, userID, projectID); err != nil {
		return model.Project{}, err
	}
	project, err := service.repo.RestoreProject(ctx, projectID, userID)
	if err != nil {
		return model.Project{}, err
	}
	return service.withMemberCount(ctx, project)
}

// DeleteProject soft-deletes a project. Owner-only. Tasks and members are
// hidden (not destroyed) — restoring is a single UPDATE away.
func (service *ProjectService) DeleteProject(ctx context.Context, userID, projectID uuid.UUID) error {
	project, err := loadOwnedProject(ctx, service.repo, userID, projectID)
	if err != nil {
		return err
	}
	return service.repo.SoftDeleteProject(ctx, project.ID)
}

// withMemberCount adds the owner-inclusive team size to one project. A live
// project always has at least its owner, so the floor is 1.
func (service *ProjectService) withMemberCount(ctx context.Context, project db.Project) (model.Project, error) {
	counts, err := service.repo.CountProjectMembersForProjects(ctx, []uuid.UUID{project.ID})
	if err != nil {
		return model.Project{}, err
	}
	mapped := toModelProject(project)
	mapped.MemberCount = max(1, counts[project.ID])
	return mapped, nil
}
