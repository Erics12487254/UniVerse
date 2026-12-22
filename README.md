# UniVerse

### An AI-Driven Automated Mini Mart Simulation

## 1. Project Overview

Galactic Mart is an AI-driven simulation project featuring an automated supermarket in a futuristic space environment.

The project explores how autonomous agents interact with a simulated shopping environment, make decisions, and respond to different scenarios.

The initial version focuses on a simple automated mini mart with two customers. Customers enter the supermarket, independently make randomized shopping decisions, purchase products, complete payment, and leave.

The long-term goal is to introduce Reinforcement Learning, cybersecurity mechanisms, and cloud infrastructure into an expandable simulation environment.

## 2. Initial Scenario — Version 0.1

**Scenario 1: Two Automated Customers**

The supermarket operates automatically without human intervention.

Simulation sequence:

1. Two customers enter the supermarket.
2. Each customer receives randomized attributes and shopping behaviour.
3. Customers select products from available inventory.
4. The automated checkout calculates their total.
5. Customers attempt to pay.
6. Successful payments update the transaction and inventory records.
7. Customers leave the supermarket.
8. The simulation records the results.

### Initial Simulation Elements

| Component | Description |
|---|---|
| Customers | Two autonomous customer agents |
| Products | A small selection of supermarket products |
| Budget | Randomized customer spending limits |
| Shopping | Randomized product selection |
| Checkout | Automatic price calculation |
| Payment | Budget and payment validation |
| Inventory | Product availability and stock updates |
| Records | Shopping and transaction history |

## 3. Project Mind Map

```mermaid
mindmap
  root((Galactic Mart))
    Machine Learning
      Customer Agents
      Randomized Behaviour
      Agent Attributes
      Reinforcement Learning
      Decision Making
      Experiments
    Cybersecurity
      Authentication
      Access Control
      Transaction Security
      Threat Detection
      Security Events
    Godot and Cloud
      3D Supermarket
      Customer Visualization
      Simulation Controls
      Cloud Infrastructure
      Data Storage
      Monitoring
    Simulation Environment
      Products
      Inventory
      Shopping
      Checkout
      Payment
      Transaction Records
```

## 4. Team Responsibilities

The project has three members, with an equal contribution target of approximately 33.3% per member.

### Member 1 — Machine Learning

**Primary responsibility: Autonomous agents and intelligent decision-making.**

- Design and implement customer agents.
- Define agent attributes and internal states.
- Implement randomized customer behaviour for the initial simulation.
- Develop Reinforcement Learning algorithms.
- Train agents to improve their decisions.
- Conduct experiments and evaluate learning performance.
- Compare randomized behaviour against learned behaviour.

### Member 2 — Cybersecurity

**Primary responsibility: Security mechanisms and threat protection.**

- Design authentication and authorization mechanisms.
- Protect customer and system access.
- Secure payment and transaction processes.
- Develop controlled cybersecurity scenarios.
- Detect suspicious activities.
- Evaluate security effectiveness and system resilience.

### Member 3 — Godot and Cloud Computing

**Primary responsibility: Simulation visualization and infrastructure.**

**Godot:**
- Build the virtual supermarket environment.
- Visualize customers and their movements.
- Implement product shelves and checkout areas.
- Display simulation events and outcomes.
- Provide simulation controls.

**Cloud Computing:**
- Design and configure cloud infrastructure.
- Support data storage and communication.
- Deploy simulation services.
- Monitor infrastructure performance.
- Evaluate scalability and resource utilization.

## 5. System Concept

The intended interaction between the components is:

```text
        Godot Environment
               |
               v
       Simulation State
               |
               v
        ML Customer Agents
               |
               v
        Customer Decisions
               |
               v
       Supermarket Processes
               |
        +------+------+
        |             |
        v             v
   Cybersecurity   Cloud Services
        |             |
        +------+------+
               |
               v
       Simulation Records
               |
               v
      Results and Evaluation
```

The exact communication architecture and interfaces will be established during development.

## 6. Development Roadmap

| Version | Development Target |
|---|---|
| 0.1 | Two customers, randomized shopping, checkout and payment |
| 0.2 | Customer attributes, product preferences and inventory management |
| 0.3 | Godot visualization and interactive simulation controls |
| 0.4 | Authentication, transaction security and controlled security scenarios |
| 0.5 | Cloud integration and persistent simulation records |
| 0.6 | Initial Reinforcement Learning implementation |
| 0.7 | Agent training and performance evaluation |
| 1.0 | Integrated simulation with ML, cybersecurity, Godot and cloud infrastructure |

*The roadmap is provisional and may change as the team evaluates its progress.*

## 7. Research Direction

The project aims to explore autonomous decision-making in a dynamic shopping environment.

Potential research areas include:

- How autonomous agents make shopping decisions under budget constraints.
- How Reinforcement Learning improves decision-making compared with randomized behaviour.
- How agents respond to changing inventory and unexpected events.
- How cybersecurity mechanisms protect automated transactions.
- How cloud infrastructure supports simulation execution and data collection.

## 8. Development Principles

- Build incrementally, starting with a small working simulation.
- Keep each member's responsibilities clearly defined.
- Establish shared interfaces before integrating components.
- Use version control and code reviews.
- Test individual components before integration.
- Record experiments and evaluate results.
- Maintain equal participation across development, integration, testing and documentation.

## 9. Project Goal

Build an expandable, AI-driven intergalactic supermarket simulation where autonomous agents shop, interact, make decisions and learn while operating within a secure and scalable virtual environment.
