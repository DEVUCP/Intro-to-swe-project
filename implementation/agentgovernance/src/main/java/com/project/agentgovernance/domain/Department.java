package com.project.agentgovernance.domain;

import jakarta.persistence.*;
import java.math.BigDecimal;
@Entity
@Table(name = "Department")
public class Department {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Department_ID")
    private Integer departmentId;

    @Column(name = "Name", nullable = false)
    private String name;

    @ManyToOne
    @JoinColumn(name = "Department_Head", nullable = false)
    private Employee departmentHead;

    @Column(name = "Budget", nullable = false)
    private BigDecimal budget;

    public Department() {}

    public Integer getDepartmentId() { return departmentId; }

    public void setDepartmentId(Integer departmentId) {this.departmentId = departmentId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public Employee getDepartmentHead() {return departmentHead;
    }
    public void setDepartmentHead(Employee departmentHead) {this.departmentHead = departmentHead; }

    public BigDecimal getBudget() { return budget;}
    public void setBudget(BigDecimal budget){ this.budget =budget; }
}