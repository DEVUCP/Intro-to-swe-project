package com.project.agentgovernance.controller;

import com.project.agentgovernance.dao.AgentDAO;
import com.project.agentgovernance.domain.Agent;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/agents")
public class AgentController {

    private final AgentDAO agentDAO;

    public AgentController(AgentDAO agentDAO) {
        this.agentDAO = agentDAO;
    }

    @GetMapping
    public List<Agent> getAllAgents() {
        return agentDAO.findAll();
    }

    @PostMapping
    public Agent registerAgent(@RequestBody Agent agent) {
        agent.setStatus("Requested");
        return agentDAO.save(agent);
    }
}