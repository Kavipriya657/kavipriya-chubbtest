package com.hcltech.day02.dto;

import com.hcltech.day02.model.User;

/**
 * Profile view returned to clients. Deliberately excludes the password and any
 * other sensitive fields.
 */
public record ProfileResponse(
        Long id,
        String name,
        String email,
        String address,
        String phoneNumber) {

    public static ProfileResponse from(User user) {
        return new ProfileResponse(
                user.getId(),
                user.getName(),
                user.getEmail(),
                user.getAddress(),
                user.getPhoneNumber());
    }
}
