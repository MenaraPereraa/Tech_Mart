package lk.menara.techmart.servlet.filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.entity.Staff;

import java.io.IOException;
import java.util.Locale;

@WebFilter(urlPatterns = {"/admin/*"})
public class AdminAuthorizationFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;
        String path = httpRequest.getRequestURI().substring(httpRequest.getContextPath().length());

        if (isPublicPath(path) || isStaticResource(path)) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = httpRequest.getSession(false);
        String role = getNormalizedRole(session);

        if (role.isEmpty()) {
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/admin/admin-login.jsp");
            return;
        }

        if ("ADMIN".equals(role) && isOperationalPage(path)
                && "POST".equalsIgnoreCase(httpRequest.getMethod())) {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Operational pages are read-only for administrators.");
            return;
        }

        if ("POST".equalsIgnoreCase(httpRequest.getMethod())
                && matchesPage(path, "/admin/stock") && !"WAREHOUSE_ADMIN".equals(role)) {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Only warehouse administrators may receive inbound stock.");
            return;
        }

        if ("POST".equalsIgnoreCase(httpRequest.getMethod())
                && matchesPage(path, "/admin/orders") && !"SELLER".equals(role)) {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Only sellers may update order statuses.");
            return;
        }

        if (isRouteAllowed(role, path)) {
            if (isReportPath(path) && !"GET".equalsIgnoreCase(httpRequest.getMethod())) {
                httpResponse.setHeader("Allow", "GET");
                httpResponse.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
                return;
            }
            chain.doFilter(request, response);
            return;
        }

        if ("BUYER".equals(role)) {
            httpResponse.sendRedirect(httpRequest.getContextPath() + "/SignIn.jsp");
        } else {
            httpResponse.sendError(HttpServletResponse.SC_FORBIDDEN, "You do not have permission to access this page.");
        }
    }

    private boolean isPublicPath(String path) {
        return "/admin/login".equals(path)
                || "/admin/admin-login.jsp".equals(path);
    }

    private boolean isStaticResource(String path) {
        if (path.startsWith("/admin/css/") || path.startsWith("/admin/js/")
                || path.startsWith("/admin/images/") || path.startsWith("/admin/assets/")) {
            return true;
        }
        String lowerPath = path.toLowerCase(Locale.ROOT);
        return lowerPath.endsWith(".css") || lowerPath.endsWith(".js")
                || lowerPath.endsWith(".png") || lowerPath.endsWith(".jpg")
                || lowerPath.endsWith(".jpeg") || lowerPath.endsWith(".gif")
                || lowerPath.endsWith(".svg") || lowerPath.endsWith(".woff")
                || lowerPath.endsWith(".woff2") || lowerPath.endsWith(".ico");
    }

    private String getNormalizedRole(HttpSession session) {
        if (session == null) return "";

        Object staffAttribute = session.getAttribute("staffUser");
        if (staffAttribute instanceof Staff staff && staff.getRole() != null
                && staff.getRole().getRoleName() != null) {
            return staff.getRole().getRoleName().trim().toUpperCase(Locale.ROOT);
        }

        Object roleAttribute = session.getAttribute("role");
        if (roleAttribute != null) {
            return roleAttribute.toString().trim().toUpperCase(Locale.ROOT);
        }
        return "";
    }

    private boolean isOperationalPage(String path) {
        return matchesPage(path, "/admin/products")
                || matchesPage(path, "/admin/warehouses")
                || matchesPage(path, "/admin/stock")
                || matchesPage(path, "/admin/orders")
                || isReportPath(path);
    }

    private boolean isReportPath(String path) {
        return isReportUiPath(path) || "/admin/reports/pdf".equals(path);
    }

    private boolean isReportUiPath(String path) {
        return "/admin/reports".equals(path) || "/admin/reports.jsp".equals(path);
    }

    private boolean matchesPage(String path, String pagePath) {
        return path.equals(pagePath) || path.equals(pagePath + ".jsp")
                || path.startsWith(pagePath + "/");
    }

    private boolean isRouteAllowed(String role, String path) {
        if ("ADMIN".equals(role)) return true;

        if ("SELLER".equals(role)) {
            return path.equals("/admin/dashboard") || path.equals("/admin/dashboard.jsp")
                    || path.startsWith("/admin/products")
                    || path.startsWith("/admin/orders")
                    || path.startsWith("/admin/stock")
                    || isReportPath(path);
        }

        if ("WAREHOUSE_ADMIN".equals(role)) {
            return path.equals("/admin/dashboard") || path.equals("/admin/dashboard.jsp")
                    || path.startsWith("/admin/warehouses")
                    || path.startsWith("/admin/stock")
                    || path.startsWith("/admin/audit-logs")
                    || isReportPath(path);
        }

        return false;
    }
}
