package com.project.agentgovernance.dao;

import com.project.agentgovernance.domain.Department;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DepartmentDAO extends JpaRepository<Department, Integer> {
}