package com.hcltech.day02.service;

import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.hcltech.day02.constant.ErrorMessages;
import com.hcltech.day02.dto.ProfileResponse;
import com.hcltech.day02.dto.UpdateProfileRequest;
import com.hcltech.day02.exception.EmailAlreadyInUseException;
import com.hcltech.day02.model.User;
import com.hcltech.day02.repository.UserRepository;

@Service
public class ProfileService {

    private final UserRepository userRepository;

    public ProfileService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Transactional(readOnly = true)
    public ProfileResponse getProfile(String currentEmail) {
        return ProfileResponse.from(loadByEmail(currentEmail));
    }

    /**
     * Updates the profile of the user identified by {@code currentEmail} (the
     * authenticated principal). If the email is being changed, the new value
     * must not already belong to another user.
     */
    @Transactional
    public ProfileResponse updateProfile(String currentEmail, UpdateProfileRequest request) {
        User user = loadByEmail(currentEmail);

        String newEmail = request.email().trim();
        if (!newEmail.equalsIgnoreCase(user.getEmail()) && userRepository.existsByEmail(newEmail)) {
            throw new EmailAlreadyInUseException(newEmail);
        }

        user.setName(request.name().trim());
        user.setEmail(newEmail);
        user.setAddress(request.address().trim());
        user.setPhoneNumber(request.phoneNumber().trim());

        return ProfileResponse.from(userRepository.save(user));
    }

    private User loadByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException(
                        String.format(ErrorMessages.USER_NOT_FOUND, email)));
    }
}
