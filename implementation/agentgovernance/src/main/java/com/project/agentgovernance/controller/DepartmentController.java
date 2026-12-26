package com.project.agentgovernance.controller;

import com.project.agentgovernance.dao.DepartmentDAO;
import com.project.agentgovernance.domain.Department;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/departments")
public class DepartmentController {

    private final DepartmentDAO departmentDAO;

    public DepartmentController(DepartmentDAO departmentDAO) {
        this.departmentDAO = departmentDAO;
    }

    @GetMapping
    public List<Department> getAllDepartments() {
        return departmentDAO.findAll();
    }
}