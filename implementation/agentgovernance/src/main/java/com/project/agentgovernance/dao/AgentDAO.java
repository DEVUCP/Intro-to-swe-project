package com.project.agentgovernance.dao;

import com.project.agentgovernance.domain.Agent;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AgentDAO extends JpaRepository<Agent, Integer> {
}