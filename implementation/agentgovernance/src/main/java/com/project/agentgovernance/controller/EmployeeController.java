package com.project.agentgovernance.controller;

import com.project.agentgovernance.dao.EmployeeDAO;
import com.project.agentgovernance.domain.Employee;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/employees")
public class EmployeeController {

    private final EmployeeDAO employeeDAO;

    public EmployeeController(EmployeeDAO employeeDAO) {
        this.employeeDAO = employeeDAO;
    }

    @GetMapping
    public List<Employee> getAllEmployees() {
        return employeeDAO.findAll();
    }
}