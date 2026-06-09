package com.hcltech.day02.controller;

import java.security.Principal;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.hcltech.day02.dto.ProfileResponse;
import com.hcltech.day02.dto.UpdateProfileRequest;
import com.hcltech.day02.service.ProfileService;

import jakarta.validation.Valid;

/**
 * Profile endpoints for the currently authenticated user. The identity is taken
 * from the security {@link Principal}, never from the request body, so a user
 * can only ever read or update their own profile.
 */
@RestController
@RequestMapping("/api/profile")
public class ProfileController {

    private final ProfileService profileService;

    public ProfileController(ProfileService profileService) {
        this.profileService = profileService;
    }

    @GetMapping
    public ProfileResponse getMyProfile(Principal principal) {
        return profileService.getProfile(principal.getName());
    }

    @PutMapping
    public ProfileResponse updateMyProfile(
            Principal principal,
            @Valid @RequestBody UpdateProfileRequest request) {
        return profileService.updateProfile(principal.getName(), request);
    }
}
