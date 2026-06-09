package com.hcltech.day02.repository;

import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hcltech.day02.model.User;

public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByEmail(String email);

    boolean existsByEmail(String email);
}
