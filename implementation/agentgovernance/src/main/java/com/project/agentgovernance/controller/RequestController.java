package com.project.agentgovernance.controller;

import com.project.agentgovernance.domain.Request;
import com.project.agentgovernance.domain.RequestService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/requests")
public class RequestController {

    private final RequestService requestService;

    public RequestController(RequestService requestService) {
        this.requestService = requestService;
    }

    @GetMapping
    public List<Request> getAllRequests() {
        return requestService.getAllRequests();
    }

    @PostMapping
    public Request submitRequest(@RequestBody Request request) {
        return requestService.submitRequest(request);
    }

    @PutMapping("/{id}/review")
    public Request reviewRequest(
            @PathVariable Integer id,
            @RequestParam Integer decisionMakerId,
            @RequestParam String decision) {

        return requestService.reviewRequest(id, decisionMakerId, decision);
    }
}