package service

import (
	"encoding/json"
	"strings"

	"github.com/jackc/pgx/v5/pgtype"

	db "server/internal/platform/db/generated"
	"server/internal/project/model"
)

// toModelProject maps the generated db.Project to the domain model.
func toModelProject(project db.Project) model.Project {
	metadata := json.RawMessage(project.Metadata)
	if len(metadata) == 0 {
		metadata = json.RawMessage("null")
	}

	return model.Project{
		ID:             project.ID,
		OwnerID:        project.OwnerID,
		Name:           project.Name,
		Summary:        project.Summary,
		Status:         project.Status,
		Metadata:       metadata,
		MemberCount:    1,
		DeletedAt:      project.DeletedAt,
		LastActivityAt: project.LastActivityAt,
		ArchivedAt:     project.ArchivedAt,
		CreatedAt:      project.CreatedAt,
		UpdatedAt:      project.UpdatedAt,
	}
}

// toModelMemberFromRow maps a membership row joined with its user identity.
func toModelMemberFromRow(row db.ListProjectMembersRow) model.ProjectMember {
	id := row.ID
	return model.ProjectMember{
		ID:          &id,
		ProjectID:   row.ProjectID,
		UserID:      row.UserID,
		Email:       row.Email,
		FirstName:   textPtr(row.FirstName),
		LastName:    textPtr(row.LastName),
		Username:    textPtr(row.Username),
		DisplayName: textPtr(row.DisplayName),
		AvatarURL:   textPtr(row.AvatarUrl),
		CreatedAt:   row.CreatedAt,
	}
}

// toModelMemberWithUser pairs a freshly created membership row with the
// identity resolved at add time.
func toModelMemberWithUser(member db.ProjectMember, user db.GetUserWithProfileRow) model.ProjectMember {
	id := member.ID
	return model.ProjectMember{
		ID:          &id,
		ProjectID:   member.ProjectID,
		UserID:      member.UserID,
		Email:       user.Email,
		FirstName:   textPtr(user.FirstName),
		LastName:    textPtr(user.LastName),
		Username:    textPtr(user.Username),
		DisplayName: textPtr(user.DisplayName),
		AvatarURL:   textPtr(user.AvatarUrl),
		CreatedAt:   member.CreatedAt,
	}
}

// toModelOwner projects the owner's identity onto a membership-shaped value.
// The owner has no membership row, so ID is nil and they joined at creation.
func toModelOwner(project db.Project, user db.GetUserWithProfileRow) model.ProjectMember {
	return model.ProjectMember{
		ProjectID:   project.ID,
		UserID:      user.ID,
		Email:       user.Email,
		FirstName:   textPtr(user.FirstName),
		LastName:    textPtr(user.LastName),
		Username:    textPtr(user.Username),
		DisplayName: textPtr(user.DisplayName),
		AvatarURL:   textPtr(user.AvatarUrl),
		IsOwner:     true,
		CreatedAt:   project.CreatedAt,
	}
}

// textPtr converts a nullable text column to an optional string.
func textPtr(value pgtype.Text) *string {
	if !value.Valid {
		return nil
	}
	return &value.String
}

// toModelTask maps the generated db.Task.
func toModelTask(task db.Task) model.Task {
	return model.Task{
		ID:          task.ID,
		ProjectID:   task.ProjectID,
		Title:       task.Title,
		Description: task.Description,
		Area:        task.Area,
		Tags:        task.Tags,
		Status:      task.Status,
		AssigneeID:  task.AssigneeID,
		DueDate:     task.DueDate,
		CreatedAt:   task.CreatedAt,
		UpdatedAt:   task.UpdatedAt,
	}
}

// trim trims surrounding whitespace from caller-supplied single words (names,
// titles) before validation and storage.
func trim(value string) string {
	return strings.TrimSpace(value)
}

// deref safely reads an optional string.
func deref(value *string) string {
	if value == nil {
		return ""
	}
	return *value
}
