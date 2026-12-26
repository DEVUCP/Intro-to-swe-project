package com.project.agentgovernance.domain;

import jakarta.persistence.*;
import java.math.BigDecimal;

@Entity
@Table(name = "Agent")
public class Agent {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Agent_ID")
    private Integer agentId;

    @Column(name = "Name")
    private String name;

    @Column(name = "Purpose")
    private String purpose;

    @ManyToOne
    @JoinColumn(name = "Owner_ID")
    private Employee owner;

    @ManyToOne
    @JoinColumn(name = "Department_ID")
    private Department department;

    @Column(name = "Model_Provider")
    private String modelProvider;

    @Column(name = "Model_Version")
    private String modelVersion;

    @Column(name = "Monthly_Limit")
    private BigDecimal monthlyLimit;

    @Column(name = "Status")
    private String status;

    @Column(name = "Current_Config_ID")
    private Integer currentConfigId;

    public Agent() {}

    public Integer getAgentId() { return agentId; }
    public void setAgentId(Integer agentId) { this.agentId = agentId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getPurpose() { return purpose; }
    public void setPurpose(String purpose) { this.purpose = purpose; }

    public Employee getOwner() { return owner; }
    public void setOwner(Employee owner) { this.owner = owner; }

    public Department getDepartment() { return department; }
    public void setDepartment(Department department) { this.department = department; }

    public String getModelProvider() { return modelProvider; }
    public void setModelProvider(String modelProvider) { this.modelProvider = modelProvider; }

    public String getModelVersion() { return modelVersion; }
    public void setModelVersion(String modelVersion) { this.modelVersion = modelVersion; }

    public BigDecimal getMonthlyLimit() { return monthlyLimit; }
    public void setMonthlyLimit(BigDecimal monthlyLimit) { this.monthlyLimit = monthlyLimit; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Integer getCurrentConfigId() { return currentConfigId; }
    public void setCurrentConfigId(Integer currentConfigId) { this.currentConfigId = currentConfigId; }
}