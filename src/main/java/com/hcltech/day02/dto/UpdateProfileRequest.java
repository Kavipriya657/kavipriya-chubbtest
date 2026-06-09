package com.hcltech.day02.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/**
 * Payload for updating the authenticated user's profile. All four fields are
 * required; partial updates are intentionally not supported by this endpoint.
 */
public record UpdateProfileRequest(

        @NotBlank(message = "name is required")
        @Size(max = 100, message = "name must be at most 100 characters")
        String name,

        @NotBlank(message = "email is required")
        @Email(message = "email must be a valid email address")
        @Size(max = 255, message = "email must be at most 255 characters")
        String email,

        @NotBlank(message = "address is required")
        @Size(max = 255, message = "address must be at most 255 characters")
        String address,

        @NotBlank(message = "phoneNumber is required")
        @Pattern(
                regexp = "^\\+?[0-9 .\\-()]{7,20}$",
                message = "phoneNumber must be 7-20 digits and may include + . - ( ) and spaces")
        String phoneNumber) {
}
