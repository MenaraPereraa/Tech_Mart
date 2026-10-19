<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en" class="font-sans">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>TechMart · Marketplace</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css"/>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:opsz,wght@14..32,400;14..32,500;14..32,600;14..32,700&display=swap"
          rel="stylesheet"/>
    <script>
        tailwind.config = {
            theme: {
                extend: {
                    fontFamily: { sans: ['Inter', 'sans-serif'] }
                }
            }
        }
    </script>
</head>
<body class="bg-slate-100 font-sans antialiased text-slate-800">

<nav class="bg-slate-900 text-white sticky top-0 z-50 shadow-lg">
    <div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex items-center justify-between h-16">

            <a href="${pageContext.request.contextPath}/index"
               class="flex items-center space-x-3 group">
                <div class="bg-indigo-600 rounded-xl w-9 h-9 flex items-center justify-center overflow-hidden shadow-md flex-shrink-0">
                    <img src="${pageContext.request.contextPath}/resources/images/TechMartLogo.png"
                         alt="TechMart Logo"
                         class="w-full h-full object-contain scale-125 brightness-0 invert"/>
                </div>
                <span class="font-bold text-xl tracking-tight group-hover:text-indigo-400 transition">
                    TechMart
                </span>
            </a>

            <div class="hidden md:flex items-center space-x-1">
                <a href="${pageContext.request.contextPath}/index"
                   class="text-slate-300 hover:text-white hover:bg-slate-800 px-4 py-2 rounded-lg text-sm font-medium transition">
                    <i class="fas fa-home mr-1.5"></i>Home
                </a>
                <a href="${pageContext.request.contextPath}/all-products"
                   class="text-slate-300 hover:text-white hover:bg-slate-800 px-4 py-2 rounded-lg text-sm font-medium transition">
                    <i class="fas fa-boxes-stacked mr-1.5"></i>Products
                </a>
                <c:if test="${sessionScope.role == 'ADMIN'}">
                    <a href="${pageContext.request.contextPath}/admin/dashboard.jsp"
                       class="text-slate-300 hover:text-white hover:bg-slate-800 px-4 py-2 rounded-lg text-sm font-medium transition">
                        <i class="fas fa-chart-line mr-1.5"></i>Dashboard
                    </a>
                </c:if>
            </div>

            <div class="flex items-center space-x-3">
                <c:choose>
                    <c:when test="${not empty sessionScope.user}">

                        <a href="${pageContext.request.contextPath}/CartServlet?action=view"
                           class="relative text-slate-300 hover:text-white transition p-2 rounded-lg hover:bg-slate-800">
                            <i class="fas fa-shopping-cart text-lg"></i>
                            <c:if test="${not empty sessionScope.cartTotalItems && sessionScope.cartTotalItems > 0}">
                                <span id="cartCount" class="absolute -top-1 -right-1 bg-indigo-600 text-white text-xs font-bold rounded-full w-5 h-5 flex items-center justify-center">
                                        ${sessionScope.cartTotalItems}
                                </span>
                            </c:if>
                        </a>

                        <div class="flex items-center space-x-2 bg-slate-800 rounded-xl px-3 py-1.5 border border-slate-700">
                            <div class="bg-indigo-600 rounded-full w-7 h-7 flex items-center justify-center text-xs font-bold text-white uppercase flex-shrink-0">
                                <%
                                    Object usernameObj = session.getAttribute("username");
                                    if (usernameObj != null && !usernameObj.toString().isEmpty()) {
                                        out.print(usernameObj.toString().substring(0, 1).toUpperCase());
                                    } else {
                                        out.print("?");
                                    }
                                %>
                            </div>
                            <div class="flex flex-col leading-tight">
                                <span class="text-white text-sm font-semibold">
                                        ${sessionScope.username}
                                </span>
                                <span class="text-indigo-400 text-xs capitalize">
                                        ${sessionScope.role}
                                </span>
                            </div>
                        </div>

                        <a href="${pageContext.request.contextPath}/LogoutServlet"
                           class="flex items-center gap-2 text-slate-300 hover:text-rose-400 hover:bg-slate-800 border border-slate-700 hover:border-rose-500 px-3 py-1.5 rounded-xl text-sm font-medium transition">
                            <i class="fas fa-arrow-right-from-bracket text-sm"></i>
                            <span class="hidden sm:inline">Logout</span>
                        </a>

                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/SignIn.jsp"
                           class="text-slate-300 hover:text-white px-4 py-2 rounded-xl text-sm font-medium transition">
                            Sign In
                        </a>
                        <a href="${pageContext.request.contextPath}/SignUp.jsp"
                           class="bg-indigo-600 hover:bg-indigo-700 text-white px-4 py-2 rounded-xl text-sm font-semibold transition shadow-lg shadow-indigo-600/20">
                            Get Started
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>

        </div>
    </div>
</nav>