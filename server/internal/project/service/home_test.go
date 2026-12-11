package service

import (
	"context"
	"testing"
	"time"

	"github.com/google/uuid"

	db "server/internal/platform/db/generated"
)

func timePtr(value time.Time) *time.Time {
	return &value
}

func TestMatchesDueBuckets(t *testing.T) {
	now := time.Date(2026, time.December, 9, 15, 0, 0, 0, time.UTC)
	at := func(day, hour int) *time.Time {
		value := time.Date(2026, time.December, day, hour, 0, 0, 0, time.UTC)
		return &value
	}

	tests := []struct {
		name   string
		due    *time.Time
		status string
		filter []string
		want   bool
	}{
		{name: "no filter keeps undated", due: nil, filter: nil, want: true},
		{name: "no filter keeps done", due: at(8, 9), status: "done", want: true},
		{name: "filter drops undated", due: nil, filter: []string{"overdue"}, want: false},
		{name: "filter drops done", due: at(8, 9), status: "done", filter: []string{"overdue"}, want: false},
		{name: "overdue", due: at(8, 9), filter: []string{"overdue"}, want: true},
		{name: "today is not overdue", due: at(9, 23), filter: []string{"overdue"}, want: false},
		{name: "today", due: at(9, 23), filter: []string{"today"}, want: true},
		{name: "this week", due: at(11, 12), filter: []string{"this_week"}, want: true},
		{name: "next week is not this week", due: at(16, 12), filter: []string{"this_week"}, want: false},
		{name: "later", due: at(16, 12), filter: []string{"later"}, want: true},
		{name: "beyond the 30-day horizon", due: timePtr(time.Date(2027, time.January, 20, 12, 0, 0, 0, time.UTC)), filter: []string{"later"}, want: false},
		{name: "combined overdue and today", due: at(9, 8), filter: []string{"overdue", "today"}, want: true},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if got := matchesDue(tt.due, tt.status, tt.filter, now); got != tt.want {
				t.Fatalf("matchesDue() = %v, want %v", got, tt.want)
			}
		})
	}
}

func TestListMineFiltersAndOrdersByDueDate(t *testing.T) {
	now := time.Now()
	projectID := uuid.New()
	userID := uuid.New()

	overdue := now.AddDate(0, 0, -2)
	today := now
	later := now.AddDate(0, 0, 3)
	done := now.AddDate(0, 0, -3)

	repo := &mockProjectRepo{
		listTasksByAssigneeFn: func(ctx context.Context, assigneeID uuid.UUID) ([]db.Task, error) {
			return []db.Task{
				{ID: uuid.New(), ProjectID: projectID, Title: "later", Status: "todo", DueDate: &later},
				{ID: uuid.New(), ProjectID: projectID, Title: "done", Status: "done", DueDate: &done},
				{ID: uuid.New(), ProjectID: projectID, Title: "today", Status: "todo", DueDate: &today},
				{ID: uuid.New(), ProjectID: projectID, Title: "undated", Status: "todo"},
				{ID: uuid.New(), ProjectID: projectID, Title: "overdue", Status: "todo", DueDate: &overdue},
			}, nil
		},
	}

	services := NewServices(repo, &mockUserLookup{})
	tasks, err := services.Tasks.ListMine(context.Background(), userID, []string{"overdue", "today"})
	if err != nil {
		t.Fatalf("ListMine() error = %v", err)
	}
	if len(tasks) != 2 {
		t.Fatalf("ListMine() returned %d tasks, want 2", len(tasks))
	}
	if tasks[0].Title != "overdue" || tasks[1].Title != "today" {
		t.Fatalf("ListMine() order = [%s, %s], want [overdue, today]", tasks[0].Title, tasks[1].Title)
	}
}

func TestListProjectsCountsMembersIncludingOwner(t *testing.T) {
	userID := uuid.New()
	ownerOnly := uuid.New()
	shared := uuid.New()
	now := time.Now()

	repo := &mockProjectRepo{
		listProjectsForUserFn: func(ctx context.Context, ownerID uuid.UUID) ([]db.Project, error) {
			return []db.Project{
				{ID: shared, Name: "Shared", LastActivityAt: now},
				{ID: ownerOnly, Name: "Owner only", LastActivityAt: now.Add(-time.Hour)},
			}, nil
		},
		countOpenTasksFn: func(ctx context.Context, projectIDs []uuid.UUID) (map[uuid.UUID]int, error) {
			return map[uuid.UUID]int{}, nil
		},
		countProjectMembersFn: func(ctx context.Context, projectIDs []uuid.UUID) (map[uuid.UUID]int, error) {
			return map[uuid.UUID]int{shared: 3, ownerOnly: 1}, nil
		},
	}

	services := NewServices(repo, &mockUserLookup{})
	projects, err := services.Project.ListProjects(context.Background(), userID)
	if err != nil {
		t.Fatalf("ListProjects() error = %v", err)
	}
	if projects[0].MemberCount != 3 {
		t.Fatalf("shared member count = %d, want 3", projects[0].MemberCount)
	}
	if projects[1].MemberCount != 1 {
		t.Fatalf("owner-only member count = %d, want 1", projects[1].MemberCount)
	}
}

func TestListProjectsSortsAndCountsOpenTasks(t *testing.T) {
	userID := uuid.New()
	older := uuid.New()
	newer := uuid.New()
	now := time.Now()

	repo := &mockProjectRepo{
		listProjectsForUserFn: func(ctx context.Context, ownerID uuid.UUID) ([]db.Project, error) {
			return []db.Project{
				{ID: older, Name: "Older", LastActivityAt: now.Add(-time.Hour)},
				{ID: newer, Name: "Newer", LastActivityAt: now},
			}, nil
		},
		countOpenTasksFn: func(ctx context.Context, projectIDs []uuid.UUID) (map[uuid.UUID]int, error) {
			return map[uuid.UUID]int{
				newer: 2,
				older: 0,
			}, nil
		},
		countProjectMembersFn: func(ctx context.Context, projectIDs []uuid.UUID) (map[uuid.UUID]int, error) {
			return map[uuid.UUID]int{newer: 1, older: 1}, nil
		},
	}

	services := NewServices(repo, &mockUserLookup{})
	projects, err := services.Project.ListProjects(context.Background(), userID)
	if err != nil {
		t.Fatalf("ListProjects() error = %v", err)
	}
	if len(projects) != 2 {
		t.Fatalf("ListProjects() returned %d projects, want 2", len(projects))
	}
	if projects[0].ID != newer || projects[1].ID != older {
		t.Fatalf("ListProjects() order = [%s, %s], want [%s, %s]", projects[0].Name, projects[1].Name, "Newer", "Older")
	}
	if projects[0].OpenTaskCount != 2 {
		t.Fatalf("newer open count = %d, want 2", projects[0].OpenTaskCount)
	}
	if projects[1].OpenTaskCount != 0 {
		t.Fatalf("older open count = %d, want 0", projects[1].OpenTaskCount)
	}
}
