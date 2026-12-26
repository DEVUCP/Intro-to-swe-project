package com.project.agentgovernance.domain;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
@Table(name = "Request")
public class Request {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Request_ID")
    private Integer requestId;

    @ManyToOne
    @JoinColumn(name = "Requester_ID")
    private Employee requester;

    @ManyToOne
    @JoinColumn(name = "Decision_Maker_ID")
    private Employee decisionMaker;

    @ManyToOne
    @JoinColumn(name = "Agent_ID")
    private Agent agent;

    @Column(name = "Request_Date")
    private LocalDateTime requestDate;

    @Column(name = "Reason")
    private String reason;

    @Column(name = "Status")
    private String status;

    public Request() {}

    public Integer getRequestId() { return requestId; }
    public void setRequestId(Integer requestId) { this.requestId = requestId; }

    public Employee getRequester() { return requester; }
    public void setRequester(Employee requester) { this.requester = requester; }

    public Employee getDecisionMaker() { return decisionMaker; }
    public void setDecisionMaker(Employee decisionMaker) { this.decisionMaker = decisionMaker; }

    public Agent getAgent() { return agent; }
    public void setAgent(Agent agent) { this.agent = agent; }

    public LocalDateTime getRequestDate() { return requestDate; }
    public void setRequestDate(LocalDateTime requestDate) { this.requestDate = requestDate; }

    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
}