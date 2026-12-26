package com.project.agentgovernance.dao;

import com.project.agentgovernance.domain.Request;
import org.springframework.data.jpa.repository.JpaRepository;

public interface RequestDAO extends JpaRepository<Request, Integer> {
}