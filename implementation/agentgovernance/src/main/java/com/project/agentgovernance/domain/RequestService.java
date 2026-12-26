package com.project.agentgovernance.domain;

import com.project.agentgovernance.dao.AgentDAO;
import com.project.agentgovernance.dao.RequestDAO;
import com.project.agentgovernance.dao.EmployeeDAO;
import com.project.agentgovernance.dao.DepartmentDAO;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class RequestService {

    private final AgentDAO agentDAO;
    private final DepartmentDAO departmentDAO;
    private final RequestDAO requestDAO;
    private final EmployeeDAO employeeDAO;

    public RequestService(AgentDAO agentDAO, DepartmentDAO departmentDAO,
                          RequestDAO requestDAO, EmployeeDAO employeeDAO) {
        this.agentDAO = agentDAO;
        this.departmentDAO = departmentDAO;
        this.requestDAO = requestDAO;
        this.employeeDAO = employeeDAO;
    }

    public List<Request> getAllRequests() {
        return requestDAO.findAll();
    }

    @Transactional
    public Request submitRequest(Request request) {
        Agent agent = request.getAgent();

        // Get the owner and department from the database
        agent.setOwner(employeeDAO.findById(agent.getOwner().getEmployeeId())
                .orElseThrow(() -> new RuntimeException("Owner not found")));

        agent.setDepartment(departmentDAO.findById(agent.getDepartment().getDepartmentId())
                .orElseThrow(() -> new RuntimeException("Department not found")));

        agent.setStatus("Pending");
        agent = agentDAO.save(agent);

        // Save the request with the agent details
        request.setRequester(employeeDAO.findById(request.getRequester().getEmployeeId())
                .orElseThrow(() -> new RuntimeException("Requester not found")));

        request.setAgent(agent);
        request.setStatus("Pending");
        request.setRequestDate(LocalDateTime.now());

        request.setDecisionMaker(employeeDAO.findById(3)
                .orElseThrow(() -> new RuntimeException("Decision Maker not found")));

        return requestDAO.save(request);
    }

    @Transactional
    public Request reviewRequest(Integer id, Integer decisionMakerId, String decision) {
        Request request = requestDAO.findById(id)
                .orElseThrow(() -> new RuntimeException("Request not found"));

        if (!decision.equalsIgnoreCase("Approved") && !decision.equalsIgnoreCase("Rejected")) {
            throw new IllegalArgumentException("Invalid decision");
        }

        Employee reviewer = employeeDAO.findById(decisionMakerId)
                .orElseThrow(() -> new RuntimeException("Employee not found"));

        request.setDecisionMaker(reviewer);
        request.setStatus(decision);

        return requestDAO.save(request);
    }
}
