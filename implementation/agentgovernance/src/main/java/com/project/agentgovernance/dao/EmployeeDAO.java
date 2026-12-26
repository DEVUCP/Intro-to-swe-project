package com.project.agentgovernance.dao;

import com.project.agentgovernance.domain.Employee;
import org.springframework.data.jpa.repository.JpaRepository;

public interface EmployeeDAO extends JpaRepository<Employee, Integer> {
}