package com.hcltech.day02.controller;

import static org.hamcrest.Matchers.is;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.httpBasic;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

@SpringBootTest
@AutoConfigureMockMvc
class ProfileControllerTest {

    private static final String EMAIL = "jane@example.com";
    private static final String PASSWORD = "password123";

    @Autowired
    private MockMvc mockMvc;

    @Test
    void unauthenticatedRequestIsRejected() throws Exception {
        mockMvc.perform(get("/api/profile"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void authenticatedUserCanUpdateOwnProfile() throws Exception {
        String body = """
                {
                  "name": "Jane Updated",
                  "email": "jane@example.com",
                  "address": "456 Oak Ave",
                  "phoneNumber": "+1 555 999 8888"
                }
                """;

        mockMvc.perform(put("/api/profile")
                        .with(httpBasic(EMAIL, PASSWORD))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name", is("Jane Updated")))
                .andExpect(jsonPath("$.address", is("456 Oak Ave")))
                .andExpect(jsonPath("$.phoneNumber", is("+1 555 999 8888")));
    }

    @Test
    void invalidPayloadReturnsBadRequest() throws Exception {
        String body = """
                {
                  "name": "",
                  "email": "not-an-email",
                  "address": "456 Oak Ave",
                  "phoneNumber": "+1 555 999 8888"
                }
                """;

        mockMvc.perform(put("/api/profile")
                        .with(httpBasic(EMAIL, PASSWORD))
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fieldErrors.name").exists())
                .andExpect(jsonPath("$.fieldErrors.email").exists());
    }
}
