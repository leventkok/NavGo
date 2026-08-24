package usecase

import (
	"context"

	"github.com/google/uuid"
	"github.com/leventkok/NavGo/internal/application/iam/dto"
	"github.com/leventkok/NavGo/internal/domain/iam/repository"
	"github.com/leventkok/NavGo/internal/domain/iam/service"
	domainErr "github.com/leventkok/NavGo/internal/shared/errors"
)

// ChangePasswordUseCase updates the authenticated user's password.
type ChangePasswordUseCase struct {
	userRepo repository.UserRepository
	auth     service.AuthService
}

// NewChangePasswordUseCase creates a new ChangePasswordUseCase.
func NewChangePasswordUseCase(userRepo repository.UserRepository, auth service.AuthService) *ChangePasswordUseCase {
	return &ChangePasswordUseCase{userRepo: userRepo, auth: auth}
}

// Execute verifies the current password and stores a new password hash.
func (uc *ChangePasswordUseCase) Execute(ctx context.Context, userID uuid.UUID, req dto.ChangePasswordRequest) error {
	user, err := uc.userRepo.GetByID(ctx, userID)
	if err != nil {
		return err
	}

	if !user.IsActive() {
		return domainErr.New(domainErr.ErrForbidden, "account is not active", nil)
	}

	if err := uc.auth.VerifyPassword(user.PasswordHash, req.CurrentPassword); err != nil {
		return domainErr.New(domainErr.ErrUnauthorized, "invalid credentials", nil)
	}

	hash, err := uc.auth.HashPassword(req.NewPassword)
	if err != nil {
		return domainErr.New(domainErr.ErrInternal, "failed to hash password", err)
	}

	user.PasswordHash = hash
	if err := uc.userRepo.Update(ctx, user); err != nil {
		return err
	}
	return nil
}
