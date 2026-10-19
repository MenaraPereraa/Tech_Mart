<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en" class="h-full">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>TechMart · Create Account</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css"/>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:opsz,wght@14..32,400;14..32,500;14..32,600;14..32,700&display=swap" rel="stylesheet"/>
    <script>
        tailwind.config = { theme: { extend: { fontFamily: { sans: ['Inter', 'sans-serif'] } } } }
    </script>
</head>
<body class="bg-slate-50 font-sans antialiased min-h-screen flex flex-col justify-center py-12 sm:px-6 lg:px-8">

<div class="sm:mx-auto w-full sm:max-w-md text-center space-y-4">
    <div class="inline-flex bg-indigo-600 rounded-xl w-11 h-11 items-center justify-center shadow-md shadow-indigo-600/20 mx-auto overflow-hidden hover:scale-105 transition-all duration-200">
        <img src="${pageContext.request.contextPath}/resources/images/TechMartLogo.png"
             alt="TechMart Logo"
             class="w-full h-full object-contain scale-125 brightness-0 invert"/>
    </div>
    <h2 class="text-3xl font-bold tracking-tight text-slate-900">Create your account</h2>
    <p class="text-sm text-slate-500">
        Already have an account?
        <a href="${pageContext.request.contextPath}/SignIn.jsp"
           class="font-medium text-indigo-600 hover:text-indigo-500 transition">Sign in</a>
    </p>
</div>

<div class="mt-8 sm:mx-auto w-full sm:max-w-md px-4 sm:px-0">
    <div class="bg-white py-8 px-6 shadow-sm border border-slate-200/60 rounded-2xl space-y-5">

        <%
            String errorMsg = (String) session.getAttribute("error");
            if (errorMsg != null) {
                session.removeAttribute("error");
        %>
        <div class="bg-red-50 border border-red-200 rounded-xl px-4 py-3 flex items-center gap-3">
            <i class="fas fa-circle-exclamation text-red-500 text-sm"></i>
            <p class="text-red-600 text-sm font-medium"><%= errorMsg %></p>
        </div>
        <% } %>

        <form action="${pageContext.request.contextPath}/register" method="POST" class="space-y-4">

            <div>
                <label for="name" class="block text-xs font-semibold text-slate-700 uppercase tracking-wider mb-1.5">
                    Full Name <span class="text-red-500">*</span>
                </label>
                <div class="relative">
                    <div class="absolute inset-y-0 left-0 pl-4 flex items-center text-slate-400 pointer-events-none">
                        <i class="far fa-user text-sm"></i>
                    </div>
                    <input type="text" name="name" id="name" required
                           placeholder="John Doe"
                           class="block w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 text-sm transition"/>
                </div>
            </div>

            <div>
                <label for="email" class="block text-xs font-semibold text-slate-700 uppercase tracking-wider mb-1.5">
                    Email Address <span class="text-red-500">*</span>
                </label>
                <div class="relative">
                    <div class="absolute inset-y-0 left-0 pl-4 flex items-center text-slate-400 pointer-events-none">
                        <i class="far fa-envelope text-sm"></i>
                    </div>
                    <input type="email" name="email" id="email" required
                           placeholder="you@example.com"
                           class="block w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 text-sm transition"/>
                </div>
            </div>

            <div>
                <label for="password" class="block text-xs font-semibold text-slate-700 uppercase tracking-wider mb-1.5">
                    Password <span class="text-red-500">*</span>
                </label>
                <div class="relative">
                    <div class="absolute inset-y-0 left-0 pl-4 flex items-center text-slate-400 pointer-events-none">
                        <i class="fas fa-lock text-sm"></i>
                    </div>
                    <input type="password" name="password" id="password" required
                           placeholder="••••••••"
                           class="block w-full pl-11 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-indigo-500 text-sm transition"/>
                </div>
            </div>

            <div class="pt-2">
                <button type="submit"
                        class="w-full flex justify-center items-center gap-2 bg-indigo-600 hover:bg-indigo-700 active:scale-95 text-white py-3 px-4 rounded-xl text-sm font-semibold shadow-lg shadow-indigo-600/20 transition">
                    Create Account <i class="fas fa-user-plus text-xs"></i>
                </button>
            </div>
        </form>

        <div class="text-center pt-2 border-t border-slate-100">
            <p class="text-sm text-slate-500">
                Already registered?
                <a href="${pageContext.request.contextPath}/SignIn.jsp"
                   class="font-semibold text-indigo-600 hover:text-indigo-500 transition ml-1">Sign in here</a>
            </p>
        </div>
    </div>
</div>

</body>
</html>