package com.hcltech.day02.config;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

import com.hcltech.day02.model.User;
import com.hcltech.day02.repository.UserRepository;

/**
 * Seeds a demo user on startup so the secured endpoint can be exercised without
 * a separate registration flow.
 *
 * <p>Login with HTTP Basic — username {@code jane@example.com}, password
 * {@code password123}.
 */
@Configuration
public class DataSeeder {

    @Bean
    CommandLineRunner seedUsers(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        return args -> {
            String email = "jane@example.com";
            if (!userRepository.existsByEmail(email)) {
                userRepository.save(new User(
                        "Jane Doe",
                        email,
                        "123 Main St, Springfield",
                        "+1 555 010 1234",
                        passwordEncoder.encode("password123")));
            }
        };
    }
}
