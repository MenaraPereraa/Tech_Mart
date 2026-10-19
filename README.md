# TechMart Marketplace

A multi-module **Jakarta EE 10** enterprise e-commerce marketplace application built for learning full-stack enterprise Java development. TechMart enables buyers to browse products, manage shopping carts, and place orders, while admins manage products, inventory, warehouses, and orders — all powered by EJB, CDI, JMS, and WebSockets on a Payara Server runtime.

> **Note:** This is an academic/learning project built on a local Payara development environment. It is not intended for production use with real payment or financial data. The PayHere payment integration is in sandbox mode and should be treated accordingly.

---

## Features

- **User Authentication**: Secure sign-up and login for Buyers and Admin staff with BCrypt password hashing and role-based session management
- **Product Catalogue**: Browse, search, and view product details with real-time inventory visibility
- **Shopping Cart**: Stateful session-scoped `CartBean` supporting add, update, and remove operations with sub-second responsiveness
- **Order Processing**: Asynchronous order placement via JMS Message-Driven Beans (MDB) for high throughput and decoupled processing
- **Payment Gateway**: PayHere payment integration with a Circuit Breaker pattern (`CircuitBreakerBean`) for resilience during gateway outages
- **Inventory & Warehouse Management**: Real-time multi-warehouse stock synchronisation with `@Singleton` `WarehouseSyncBean` to prevent overselling
- **Stock Alerts**: Low-stock detection and automated alert generation via `StockAlertBean`
- **WebSocket Real-Time Updates**: Live stock level broadcasts to connected clients via `StockWebSocket`
- **Admin Dashboard**: Order management, product/inventory management, staff management, and live NFR metrics
- **JMS Messaging**: Asynchronous internal notifications and order queue processing using Payara's built-in JMS provider (MDB + queue producer)
- **Audit Logging**: Entity lifecycle audit trail via `AuditListener`
- **NFR Metrics**: Real-time performance monitoring with `PerformanceInterceptor`, `PerformanceFilter`, and `PerformanceMonitorBean`

---

## Tech Stack

### Backend (Jakarta EE 10)
| Layer | Technology |
|---|---|
| Application Server | Payara Server 6.2025.11 |
| Java Version | Java 17 |
| EJB / CDI | Jakarta EJB 4.0, CDI 4.0 |
| Persistence | JPA / Hibernate (via `HibernateUtil`) |
| Messaging | Jakarta JMS — MDB (`OrderProcessorMDB`, `InventoryTopicSubscriberMDB`), `OrderQueueProducer` |
| WebSocket | Jakarta WebSocket (`StockWebSocket`) |
| Email | Jakarta Mail via `MailService` (`@Asynchronous`) |
| Security | BCrypt password hashing (`jbcrypt 0.4`) |
| Payment | PayHere (sandbox) with Circuit Breaker (`CircuitBreakerBean`) |
| JSON | Google Gson 2.8.9 |

### Frontend (Web Module)
| Layer | Technology |
|---|---|
| View Layer | JSP (Jakarta Server Pages) + JSTL 3.0 |
| Servlets | Jakarta Servlet (20+ servlet controllers) |
| Client-side | Vanilla JavaScript |
| Styling | CSS |

### Build & Infrastructure
| Tool | Details |
|---|---|
| Build | Apache Maven (multi-module POM) |
| App Server | Payara Server 6.2025.11 (built-in JMS, EJB, CDI, WebSocket) |
| Database | MySQL (via JDBC connection pool on Payara) |

### Testing
| Tool | Purpose |
|---|---|
| JUnit 5 | Unit test framework |
| Arquillian | In-container EJB/CDI integration testing (Weld embedded) |
| Mockito 4 | Mocking framework |
| Postman | REST/Servlet API manual testing |
| JMeter | Performance & scalability testing (10,000+ concurrent users) |

---

## Project Structure

```
Tech_Mart/                          # Root Maven multi-module project
├── techmart-core/                  # Shared entities, DTOs, interfaces, WebSocket, utilities
│   └── src/main/java/lk/menara/techmart/core/
│       ├── entity/                 # JPA entities (User, Product, Order, CartItem, Warehouse,
│       │                           #   WarehouseStock, StockMovement, StockAlert, Payment …)
│       ├── dto/                    # Data Transfer Objects (OrderDTO, ProductDTO, UserDTO,
│       │                           #   WarehouseDTO, DashboardStatsDTO)
│       ├── service/                # EJB service interfaces (IOrderService, ProductInterface,
│       │                           #   PaymentServiceInterface, StockServiceInterface …)
│       ├── audit/AuditListener.java  # JPA entity lifecycle audit listener
│       ├── websocket/StockWebSocket.java  # Jakarta WebSocket endpoint (real-time stock alerts)
│       └── util/HibernateUtil.java
│
├── techmart-ejb/                   # Core EJB business logic module
│   └── src/main/java/lk/menara/techmart/ejb/
│       ├── bean/                   # CartBean (@Stateful/@SessionScoped), DashboardServiceBean,
│       │                           #   PerformanceMonitorBean, RoleSeederBean, StaffServiceBean,
│       │                           #   StockService, UserServiceBean, WarehouseServiceBean,
│       │                           #   WarehouseStockBean, WarehouseSyncBean (@Singleton)
│       ├── services/               # InventoryBean, OrderAdminServiceBean, OrderService,
│       │                           #   PaymentService, ProductService, StockAlertBean
│       ├── messaging/              # OrderProcessorMDB (MDB), InventoryTopicSubscriberMDB (MDB),
│       │                           #   OrderQueueProducer, MailService (@Asynchronous)
│       ├── interceptor/PerformanceInterceptor.java
│       └── filter/PerformanceFilter.java
│   └── src/test/java/…/services/  # JUnit 5 + Arquillian test classes
│       ├── OrderServiceTest.java
│       ├── ProductServiceTest.java
│       └── StockAlertBeanTest.java
│
├── techmart-payment/               # Payment EJB module (PayHere integration)
│   └── src/main/java/…/
│       ├── CircuitBreakerBean.java # Circuit Breaker pattern for payment gateway resilience
│       ├── PaymentGatewayBean.java
│       ├── PayHereConfig.java
│       ├── PayHereHashUtil.java
│       ├── PaymentFormData.java
│       └── PaymentResult.java
│
├── techmart-web/                   # Servlet + JSP WAR module (web frontend)
│   └── src/main/java/lk/menara/techmart/servlet/
│       │   # 20+ Jakarta Servlet controllers:
│       ├── LoginServlet.java / RegisterServlet.java / LogoutServlet.java
│       ├── CartServlet.java / PlaceOrderServlet.java / OrderSuccessServlet.java
│       ├── AllProductsServlet.java / SingleProductView.java
│       ├── AdminDashboardServlet.java / AdminProductServlet.java
│       ├── AdminOrderServlet.java / StockServlet.java / WarehouseServlet.java
│       ├── NFRMetricsServlet.java / NFRMetricsApiServlet.java / AuditLogServlet.java
│       └── PayHereNotifyServlet.java (payment webhook)
│   └── src/main/webapp/
│       ├── index.jsp / all-products.jsp / single-product.jsp
│       ├── cart.jsp / placeOrder.jsp / orderSuccess.jsp
│       ├── SignIn.jsp / SignUp.jsp / notify.jsp / header.jsp
│       └── admin/                  # Admin dashboard, orders, products, stock,
│                                   #   warehouses, NFR metrics, audit logs
│
└── techmart-ear/                   # Enterprise Application Archive (EAR) assembler
```

---

## Getting Started

### Prerequisites

- Java 17 (JDK)
- Apache Maven 3.8+
- Payara Server 6.2025.11
- MySQL 8.x

---

### 1 — Database Setup

Create the database and configure a JDBC connection pool on Payara:

```sql
CREATE DATABASE techmart;
```

In the Payara Admin Console (`http://localhost:4848`):

1. **Resources → JDBC → Connection Pools** → New pool pointing to your MySQL instance
2. **Resources → JDBC → JDBC Resources** → Create resource with JNDI name `jdbc/TechMart`

---

### 2 — JMS Setup (Payara built-in JMS)

In the Payara Admin Console:

1. **Resources → JMS Resources → Connection Factories** → Create `jms/OrderConnectionFactory`
2. **Resources → JMS Resources → Destination Resources** → Create Queue `jms/OrderQueue` and Topic `jms/InventoryTopic`

---

### 3 — Mail Session Setup

In the Payara Admin Console:

```
JNDI name: mail/TechMartMailSession
Host: smtp.example.com
From: noreply@techmart.lk
```

---

### 4 — Build the Project

```bash
# Clone the repository
git clone https://github.com/your-username/techmart.git
cd techmart

# Build all modules
mvn clean package
```

---

### 5 — Deploy to Payara

```bash
# Via asadmin CLI
$PAYARA_HOME/bin/asadmin deploy techmart-ear/target/techmart-ear-1.0.ear

# Or deploy via the Admin Console:
# http://localhost:4848 → Applications → Deploy
```

Access the application at: **[http://localhost:8080/techmart-web-1.0](http://localhost:8080/techmart-web-1.0)**  
Admin portal: **[http://localhost:8080/techmart-web-1.0/admin/admin-login.jsp](http://localhost:8080/techmart-web-1.0/admin/admin-login.jsp)**

---

## Role Guide

| Role | Landing Page | Key Capabilities |
|---|---|---|
| **Buyer** | `index.jsp` | Browse products, manage cart, place & pay for orders, view order history |
| **Admin / Staff** | `admin/admin-login.jsp` | Dashboard analytics, product & inventory management, order processing, warehouse management, stock alerts, NFR metrics, audit logs |

---

## Testing

Three JUnit 5 + Arquillian test classes in `techmart-ejb`:

| Test Class | Coverage |
|---|---|
| `OrderServiceTest` | Order placement, status transitions, validation |
| `ProductServiceTest` | Product CRUD, search, inventory visibility |
| `StockAlertBeanTest` | Low-stock detection, alert generation |

```bash
# Run tests (Arquillian weld-embedded — no running server required)
mvn test -pl techmart-ejb
```

### Performance & Scalability (from test report)

| Scenario | Result |
|---|---|
| 10,000 concurrent logins | 0% error rate — `@Stateless` pool handles all requests |
| 10,000 concurrent cart additions | Carts stay independent — `@Stateful/@SessionScoped` works correctly |
| WebSocket real-time stock update | < 200ms delivery to connected clients |
| JMS async order notifications | Messages queued and processed by MDB without delay |
| Circuit Breaker (5+ payment failures) | State transitions CLOSED → OPEN correctly |

---

## Architecture Decisions

| Design Area | Chosen Approach | Justification |
|---|---|---|
| Architecture | Monolithic Jakarta EE EAR | Strong transactional integrity; reduced deployment complexity |
| Communication | JAX-RS + Jakarta WebSocket | Real-time stock updates essential for a marketplace |
| Persistence | JPA with Hibernate | ACID compliance for financial order management |
| Server | Payara Server | Full Jakarta EE 10 support — EJB, JMS, WebSocket out-of-the-box |
| Resilience | Circuit Breaker (EJB) | Prevents cascading failure during payment gateway outages |

---

## Deployment

### Payara Server (on-premises)

```bash
mvn clean package -DskipTests
$PAYARA_HOME/bin/asadmin start-domain
$PAYARA_HOME/bin/asadmin deploy techmart-ear/target/techmart-ear-1.0.ear
```

### Cloud

| Platform | Approach |
|---|---|
| Payara Cloud | Upload EAR directly via Payara Cloud dashboard |
| Railway / Render | Containerise Payara + app with Docker, provision MySQL |
| Kubernetes | Package with Helm chart; use Nginx ingress for load balancing |

---

## License

[Custom License](LICENSE) — Personal / academic use only. Commercial use and redistribution are not permitted.
