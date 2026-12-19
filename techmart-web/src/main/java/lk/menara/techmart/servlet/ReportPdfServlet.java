package lk.menara.techmart.servlet;

import jakarta.ejb.EJB;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import lk.menara.techmart.core.dto.OrderDTO;
import lk.menara.techmart.core.entity.Product;
import lk.menara.techmart.core.entity.Role;
import lk.menara.techmart.core.entity.Staff;
import lk.menara.techmart.core.entity.StockMovement;
import lk.menara.techmart.core.entity.Warehouse;
import lk.menara.techmart.core.entity.WarehouseStock;
import lk.menara.techmart.core.service.OrderAdminServiceInterface;
import lk.menara.techmart.core.service.ProductInterface;
import lk.menara.techmart.core.service.StockServiceInterface;
import lk.menara.techmart.core.service.WarehouseServiceInterface;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.common.PDRectangle;
import org.apache.pdfbox.pdmodel.font.PDFont;
import org.apache.pdfbox.pdmodel.font.PDType1Font;

import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.lang.reflect.Method;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Date;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;

@WebServlet(name = "ReportPdfServlet", urlPatterns = {"/admin/reports/pdf"})
public class ReportPdfServlet extends HttpServlet {
    private static final DateTimeFormatter DATE_TIME_FORMAT =
            DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private static final float PAGE_W = PDRectangle.A4.getHeight();
    private static final float PAGE_H = PDRectangle.A4.getWidth();
    private static final float MARGIN = 36f;
    private static final float TABLE_W = PAGE_W - 2 * MARGIN;
    private static final float BOTTOM = 48f;
    private static final float HEADER_BAR_H = 46f;
    private static final float ACCENT_H = 3f;
    private static final float TABLE_HEAD_H = 22f;
    private static final float CELL_PAD = 6f;
    private static final float ROW_PAD = 4f;
    private static final float ROW_FONT_SIZE = 8.5f;
    private static final float LEADING = 11f;
    private static final int MAX_CELL_LINES = 2;

    private static final Color NAVY = new Color(0x0F172A);
    private static final Color INDIGO = new Color(0x4F46E5);
    private static final Color INDIGO_SOFT = new Color(0xEEF2FF);
    private static final Color TEXT = new Color(0x1E293B);
    private static final Color MUTED = new Color(0x64748B);
    private static final Color ZEBRA = new Color(0xF1F5F9);
    private static final Color LINE = new Color(0xE2E8F0);
    private static final Color WHITE = Color.WHITE;

    @EJB
    private OrderAdminServiceInterface orderAdminService;

    @EJB
    private ProductInterface productService;

    @EJB
    private WarehouseServiceInterface warehouseService;

    @EJB
    private StockServiceInterface stockService;

    private record Report(String title, String[] headers, float[] weights, List<String[]> rows, List<String[]> kpis) {
    }

    @Override
    protected void service(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!"GET".equalsIgnoreCase(request.getMethod())) {
            response.setHeader("Allow", "GET");
            response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED);
            return;
        }
        super.service(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        String role = getNormalizedRole(session);
        if (!isKnownRole(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String type = request.getParameter("type");
        type = type == null ? "" : type.trim().toLowerCase(Locale.ROOT);
        if (!isTypeAllowed(role, type)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Report type is not allowed.");
            return;
        }

        Report report = loadReport(type);
        byte[] pdf = new ReportRenderer(report, getStaffName(session), getRoleDisplayName(role),
                LocalDateTime.now().format(DATE_TIME_FORMAT)).render();

        response.setContentType("application/pdf");
        String disposition = "1".equals(request.getParameter("download")) ? "attachment" : "inline";
        response.setHeader("Content-Disposition",
                disposition + "; filename=\"" + type + "_report.pdf\"");
        response.setHeader("Cache-Control", "no-store");
        response.setContentLengthLong(pdf.length);
        response.getOutputStream().write(pdf);
    }

    private String getNormalizedRole(HttpSession session) {
        if (session == null) return "";

        Object staffAttribute = session.getAttribute("staffUser");
        if (staffAttribute instanceof Staff staff) {
            Role staffRole = staff.getRole();
            if (staffRole != null && staffRole.getRoleName() != null) {
                return staffRole.getRoleName().trim().toUpperCase(Locale.ROOT);
            }
        }

        Object roleAttribute = session.getAttribute("role");
        return roleAttribute == null ? "" : roleAttribute.toString().trim().toUpperCase(Locale.ROOT);
    }

    private String getStaffName(HttpSession session) {
        if (session == null) return "Staff";
        Object staffAttribute = session.getAttribute("staffUser");
        if (staffAttribute == null) return "Staff";
        for (String getter : new String[]{"getFullName", "getName", "getUsername", "getEmail"}) {
            try {
                Method method = staffAttribute.getClass().getMethod(getter);
                Object result = method.invoke(staffAttribute);
                if (result != null && !result.toString().isBlank()) {
                    return result.toString().trim();
                }
            } catch (ReflectiveOperationException ignored) {
            }
        }
        return "Staff";
    }

    private String getRoleDisplayName(String role) {
        return switch (role) {
            case "WAREHOUSE_ADMIN" -> "Warehouse Admin";
            case "SELLER" -> "Seller";
            case "ADMIN" -> "Admin";
            default -> role;
        };
    }

    private String normalizeOrderStatus(String status) {
        if (status == null || status.isBlank()) return "-";
        String normalized = status.trim().toUpperCase(Locale.ROOT).replace(' ', '_');
        return switch (normalized) {
            case "PENDING" -> "Pending";
            case "PROCESSING" -> "Processing";
            case "COMPLETED" -> "Completed";
            case "CANCELLED" -> "Cancelled";
            case "PAID" -> "Paid";
            case "DELIVERED" -> "Delivered";
            default -> toTitleCase(normalized.replace('_', ' '));
        };
    }

    private String formatMovementType(String type) {
        if (type == null || type.isBlank()) return "";
        return switch (type.trim().toUpperCase(Locale.ROOT)) {
            case "IN" -> "Inbound";
            case "OUT" -> "Outbound";
            case "LOG" -> "Log";
            default -> toTitleCase(type.trim().replace('_', ' '));
        };
    }

    private String toTitleCase(String value) {
        String[] words = value.toLowerCase(Locale.ROOT).split("\\s+");
        StringBuilder result = new StringBuilder();
        for (String word : words) {
            if (word.isEmpty()) continue;
            if (!result.isEmpty()) result.append(' ');
            result.append(word.substring(0, 1).toUpperCase(Locale.ROOT)).append(word.substring(1));
        }
        return result.toString();
    }

    private boolean isKnownRole(String role) {
        return "ADMIN".equals(role) || "SELLER".equals(role) || "WAREHOUSE_ADMIN".equals(role);
    }

    private boolean isTypeAllowed(String role, String type) {
        if ("ADMIN".equals(role)) {
            return List.of("orders", "products", "warehouses", "stock", "audit").contains(type);
        }
        if ("SELLER".equals(role)) {
            return "orders".equals(type) || "products".equals(type);
        }
        if ("WAREHOUSE_ADMIN".equals(role)) {
            return "warehouses".equals(type) || "stock".equals(type) || "audit".equals(type);
        }
        return false;
    }

    private Report loadReport(String type) {
        List<String[]> rows = new ArrayList<>();
        List<String[]> kpis = new ArrayList<>();
        switch (type) {
            case "orders" -> {
                long totalQuantity = 0;
                Set<String> distinctProducts = new HashSet<>();
                List<OrderDTO> orders = safeList(orderAdminService.getAllOrders());
                for (OrderDTO order : orders) {
                    rows.add(new String[]{
                            value(order.getId()), value(order.getCreatedAt()), value(order.getProductName()),
                            value(order.getQuantity()), normalizeOrderStatus(order.getStatus())});
                    totalQuantity += toLong(order.getQuantity());
                    if (order.getProductName() != null) distinctProducts.add(order.getProductName());
                }
                kpis.add(new String[]{"Total orders", String.valueOf(orders.size())});
                kpis.add(new String[]{"Total quantity", String.valueOf(totalQuantity)});
                kpis.add(new String[]{"Distinct products", String.valueOf(distinctProducts.size())});
                return new Report("Orders Report",
                        new String[]{"ID", "Date", "Product", "Quantity", "Status"},
                        new float[]{0.7f, 1.5f, 3.2f, 0.9f, 1.3f}, rows, kpis);
            }
            case "products" -> {
                long active = 0;
                List<Product> products = safeList(productService.getAllProducts());
                for (Product product : products) {
                    rows.add(new String[]{
                            value(product.getId()), value(product.getTitle()), value(product.getBrand()),
                            value(product.getModel()), value(product.getPrice()), value(product.getStock()),
                            product.isActive() ? "Yes" : "No"});
                    if (product.isActive()) active++;
                }
                kpis.add(new String[]{"Total products", String.valueOf(products.size())});
                kpis.add(new String[]{"Active", String.valueOf(active)});
                kpis.add(new String[]{"Inactive", String.valueOf(products.size() - active)});
                return new Report("Products Report",
                        new String[]{"ID", "Product", "Brand", "Model", "Price", "Stock", "Active"},
                        new float[]{0.7f, 3.2f, 1.4f, 1.8f, 1.1f, 0.8f, 0.8f}, rows, kpis);
            }
            case "warehouses" -> {
                long active = 0;
                List<Warehouse> warehouses = safeList(warehouseService.getAllWarehouses());
                for (Warehouse warehouse : warehouses) {
                    rows.add(new String[]{
                            value(warehouse.getId()), value(warehouse.getName()), value(warehouse.getLocation()),
                            warehouse.isActive() ? "Yes" : "No"});
                    if (warehouse.isActive()) active++;
                }
                kpis.add(new String[]{"Total warehouses", String.valueOf(warehouses.size())});
                kpis.add(new String[]{"Active", String.valueOf(active)});
                kpis.add(new String[]{"Inactive", String.valueOf(warehouses.size() - active)});
                return new Report("Warehouses Report",
                        new String[]{"ID", "Name", "Location", "Active"},
                        new float[]{0.7f, 2.6f, 3.6f, 0.9f}, rows, kpis);
            }
            case "stock" -> {
                long totalUnits = 0;
                Set<String> distinctWarehouses = new HashSet<>();
                List<WarehouseStock> batches = safeList(stockService.getStockBatchesForReport());
                for (WarehouseStock batch : batches) {
                    String warehouseName = batch.getWarehouse() == null ? null : batch.getWarehouse().getName();
                    rows.add(new String[]{
                            value(batch.getBatchCode()),
                            value(batch.getProduct() == null ? null : batch.getProduct().getTitle()),
                            value(warehouseName), value(batch.getStock()), value(batch.getCostPrice()),
                            value(batch.getSellingPrice()), value(batch.getAddedDate())});
                    totalUnits += toLong(batch.getStock());
                    if (warehouseName != null) distinctWarehouses.add(warehouseName);
                }
                kpis.add(new String[]{"Total batches", String.valueOf(batches.size())});
                kpis.add(new String[]{"Total units", String.valueOf(totalUnits)});
                kpis.add(new String[]{"Warehouses", String.valueOf(distinctWarehouses.size())});
                return new Report("Stock Report",
                        new String[]{"Batch", "Product", "Warehouse", "Quantity", "Cost", "Price", "Added"},
                        new float[]{1.6f, 2.8f, 1.9f, 0.9f, 1.0f, 1.0f, 1.5f}, rows, kpis);
            }
            case "audit" -> {
                Set<String> distinctWarehouses = new HashSet<>();
                List<StockMovement> movements = safeList(warehouseService.getAllStockMovements());
                int movementCount = 0;
                for (StockMovement movement : movements) {
                    if (movement == null) continue;
                    String warehouseName = movement.getWarehouse() == null ? null : movement.getWarehouse().getName();
                    String[] row = {
                            optionalValue(movement.getId()), optionalValue(movement.getTimestamp()),
                            optionalValue(warehouseName), formatMovementType(movement.getType()),
                            optionalValue(movement.getRemarks())};
                    if (String.join("", row).isEmpty()) continue;
                    rows.add(row);
                    movementCount++;
                    if (warehouseName != null) distinctWarehouses.add(warehouseName);
                }
                kpis.add(new String[]{"Total movements", String.valueOf(movementCount)});
                kpis.add(new String[]{"Warehouses involved", String.valueOf(distinctWarehouses.size())});
                return new Report("Stock Audit Report",
                        new String[]{"ID", "Time", "Warehouse", "Type", "Remarks"},
                        new float[]{0.7f, 1.5f, 2.0f, 1.2f, 3.5f}, rows, kpis);
            }
            default -> throw new IllegalArgumentException("Unsupported report type.");
        }
    }

    private final class ReportRenderer {
        private final Report report;
        private final String staffName;
        private final String role;
        private final String generated;
        private final float[] widths;
        private final List<PDPage> pages = new ArrayList<>();
        private PDDocument document;
        private PDPageContentStream content;
        private float y;

        ReportRenderer(Report report, String staffName, String role, String generated) {
            this.report = report;
            this.staffName = staffName;
            this.role = role;
            this.generated = generated;
            float sum = 0;
            for (float weight : report.weights()) sum += weight;
            this.widths = new float[report.weights().length];
            for (int i = 0; i < widths.length; i++) {
                widths[i] = report.weights()[i] / sum * TABLE_W;
            }
        }

        byte[] render() throws IOException {
            try (PDDocument doc = new PDDocument(); ByteArrayOutputStream output = new ByteArrayOutputStream()) {
                document = doc;
                newPage(true);
                drawTableHeader();
                if (report.rows().isEmpty()) {
                    drawEmptyRow();
                } else {
                    for (int i = 0; i < report.rows().size(); i++) {
                        drawRow(report.rows().get(i), i);
                    }
                }
                content.close();
                drawFooters();
                doc.save(output);
                return output.toByteArray();
            }
        }

        private void newPage(boolean first) throws IOException {
            PDPage page = new PDPage(new PDRectangle(PAGE_W, PAGE_H));
            document.addPage(page);
            pages.add(page);
            content = new PDPageContentStream(document, page);

            fillRect(0, PAGE_H - HEADER_BAR_H, PAGE_W, HEADER_BAR_H, NAVY);
            fillRect(0, PAGE_H - HEADER_BAR_H - ACCENT_H, PAGE_W, ACCENT_H, INDIGO);
            drawText(PDType1Font.HELVETICA_BOLD, 18, WHITE, MARGIN, PAGE_H - 30, "TechMart");
            String right = "Admin Reports";
            drawText(PDType1Font.HELVETICA, 10, new Color(0xC7D2FE),
                    PAGE_W - MARGIN - textWidth(PDType1Font.HELVETICA, 10, right), PAGE_H - 29, right);

            if (first) {
                float top = PAGE_H - HEADER_BAR_H - ACCENT_H;
                drawText(PDType1Font.HELVETICA_BOLD, 20, NAVY, MARGIN, top - 32, report.title());
                float x = MARGIN;
                float metaY = top - 50;
                x = drawPair("Generated", generated, x, metaY) + 22;
                x = drawPair("Staff", staffName, x, metaY) + 22;
                drawPair("Role", role, x, metaY);
                y = metaY - 18;
                drawKpis();
            } else {
                drawText(PDType1Font.HELVETICA_BOLD, 10, MUTED, MARGIN,
                        PAGE_H - HEADER_BAR_H - ACCENT_H - 22, report.title() + " (continued)");
                y = PAGE_H - HEADER_BAR_H - ACCENT_H - 34;
            }
        }

        private float drawPair(String label, String text, float x, float baseline) throws IOException {
            String labelText = toPdfText(label) + ": ";
            drawText(PDType1Font.HELVETICA, 9, MUTED, x, baseline, labelText);
            float valueX = x + textWidth(PDType1Font.HELVETICA, 9, labelText);
            String safe = toPdfText(text);
            drawText(PDType1Font.HELVETICA_BOLD, 9, TEXT, valueX, baseline, safe);
            return valueX + textWidth(PDType1Font.HELVETICA_BOLD, 9, safe);
        }

        private void drawKpis() throws IOException {
            List<String[]> kpis = report.kpis();
            if (kpis.isEmpty()) return;
            float gap = 10f;
            float height = 44f;
            float boxW = (TABLE_W - gap * (kpis.size() - 1)) / kpis.size();
            float boxTop = y;
            for (int i = 0; i < kpis.size(); i++) {
                float x = MARGIN + i * (boxW + gap);
                fillRect(x, boxTop - height, boxW, height, INDIGO_SOFT);
                fillRect(x, boxTop - height, 3, height, INDIGO);
                drawText(PDType1Font.HELVETICA_BOLD, 7.5f, MUTED, x + 12, boxTop - 15,
                        toPdfText(kpis.get(i)[0]).toUpperCase(Locale.ROOT));
                drawText(PDType1Font.HELVETICA_BOLD, 15, NAVY, x + 12, boxTop - 35, toPdfText(kpis.get(i)[1]));
            }
            y = boxTop - height - 18;
        }

        private void drawTableHeader() throws IOException {
            fillRect(MARGIN, y - TABLE_HEAD_H, TABLE_W, TABLE_HEAD_H, NAVY);
            float x = MARGIN;
            for (int i = 0; i < widths.length; i++) {
                List<String> lines = wrapCell(report.headers()[i], PDType1Font.HELVETICA_BOLD, 8.5f,
                        widths[i] - 2 * CELL_PAD, 1);
                drawText(PDType1Font.HELVETICA_BOLD, 8.5f, WHITE, x + CELL_PAD, y - 14.5f, lines.get(0));
                x += widths[i];
            }
            y -= TABLE_HEAD_H;
        }

        private void drawRow(String[] row, int index) throws IOException {
            List<List<String>> cells = new ArrayList<>();
            int maxLines = 1;
            for (int i = 0; i < widths.length; i++) {
                List<String> lines = wrapCell(row[i], PDType1Font.HELVETICA, ROW_FONT_SIZE,
                        widths[i] - 2 * CELL_PAD, MAX_CELL_LINES);
                cells.add(lines);
                maxLines = Math.max(maxLines, lines.size());
            }
            float rowH = maxLines * LEADING + 2 * ROW_PAD;
            if (y - rowH < BOTTOM) {
                content.close();
                newPage(false);
                drawTableHeader();
            }
            if (index % 2 == 1) {
                fillRect(MARGIN, y - rowH, TABLE_W, rowH, ZEBRA);
            }
            fillRect(MARGIN, y - rowH, TABLE_W, 0.5f, LINE);
            float x = MARGIN;
            for (int i = 0; i < widths.length; i++) {
                List<String> lines = cells.get(i);
                for (int k = 0; k < lines.size(); k++) {
                    drawText(PDType1Font.HELVETICA, ROW_FONT_SIZE, TEXT, x + CELL_PAD,
                            y - ROW_PAD - 8f - k * LEADING, lines.get(k));
                }
                x += widths[i];
            }
            y -= rowH;
        }

        private void drawEmptyRow() throws IOException {
            float rowH = 30f;
            fillRect(MARGIN, y - rowH, TABLE_W, rowH, ZEBRA);
            drawText(PDType1Font.HELVETICA_OBLIQUE, 9, MUTED, MARGIN + CELL_PAD, y - 19, "No records found.");
            y -= rowH;
        }

        private void drawFooters() throws IOException {
            int total = pages.size();
            for (int i = 0; i < total; i++) {
                try (PDPageContentStream footer = new PDPageContentStream(document, pages.get(i),
                        PDPageContentStream.AppendMode.APPEND, true, true)) {
                    footer.setNonStrokingColor(LINE);
                    footer.addRect(MARGIN, 36, TABLE_W, 0.5f);
                    footer.fill();
                    String left = "TechMart Admin  -  Confidential  -  " + report.title();
                    String pageText = "Page " + (i + 1) + " of " + total;
                    writeText(footer, PDType1Font.HELVETICA, 8, MUTED, MARGIN, 24, left);
                    writeText(footer, PDType1Font.HELVETICA, 8, MUTED,
                            PAGE_W - MARGIN - textWidth(PDType1Font.HELVETICA, 8, pageText), 24, pageText);
                }
            }
        }

        private void fillRect(float x, float yPos, float w, float h, Color color) throws IOException {
            content.setNonStrokingColor(color);
            content.addRect(x, yPos, w, h);
            content.fill();
        }

        private void drawText(PDFont font, float size, Color color, float x, float baseline, String text)
                throws IOException {
            writeText(content, font, size, color, x, baseline, text);
        }
    }

    private void writeText(PDPageContentStream stream, PDFont font, float size, Color color, float x,
                           float baseline, String text) throws IOException {
        stream.beginText();
        stream.setFont(font, size);
        stream.setNonStrokingColor(color);
        stream.newLineAtOffset(x, baseline);
        stream.showText(toPdfText(text));
        stream.endText();
    }

    private float textWidth(PDFont font, float size, String text) throws IOException {
        return font.getStringWidth(toPdfText(text)) / 1000f * size;
    }

    private List<String> wrapCell(String text, PDFont font, float size, float maxWidth, int maxLines)
            throws IOException {
        List<String> lines = new ArrayList<>();
        String remaining = toPdfText(text).trim();
        if (remaining.isEmpty()) return lines;
        while (!remaining.isEmpty() && lines.size() < maxLines) {
            if (textWidth(font, size, remaining) <= maxWidth) {
                lines.add(remaining);
                break;
            }
            if (lines.size() == maxLines - 1) {
                lines.add(ellipsize(remaining, font, size, maxWidth));
                break;
            }
            int cut = fitLength(remaining, font, size, maxWidth);
            int space = remaining.lastIndexOf(' ', cut);
            int breakAt = space > 0 ? space : cut;
            lines.add(remaining.substring(0, breakAt).trim());
            remaining = remaining.substring(breakAt).trim();
        }
        return lines;
    }

    private int fitLength(String text, PDFont font, float size, float maxWidth) throws IOException {
        int n = 0;
        while (n < text.length() && textWidth(font, size, text.substring(0, n + 1)) <= maxWidth) {
            n++;
        }
        return Math.max(n, 1);
    }

    private String ellipsize(String text, PDFont font, float size, float maxWidth) throws IOException {
        String trimmed = text;
        while (!trimmed.isEmpty() && textWidth(font, size, trimmed + "...") > maxWidth) {
            trimmed = trimmed.substring(0, trimmed.length() - 1);
        }
        return trimmed.stripTrailing() + "...";
    }

    private String toPdfText(String text) {
        if (text == null) return "";
        StringBuilder safe = new StringBuilder(text.length());
        for (int i = 0; i < text.length(); i++) {
            char character = text.charAt(i);
            safe.append(character >= 32 && character <= 126 ? character : '?');
        }
        return safe.toString();
    }

    private String value(Object value) {
        if (value == null) return "-";
        if (value instanceof LocalDateTime dateTime) return DATE_TIME_FORMAT.format(dateTime);
        if (value instanceof Date date) return new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm").format(date);
        return value.toString();
    }

    private String optionalValue(Object value) {
        return value == null ? "" : value(value);
    }

    private long toLong(Object value) {
        if (value instanceof Number number) return number.longValue();
        if (value == null) return 0;
        try {
            return Long.parseLong(value.toString().trim());
        } catch (NumberFormatException ex) {
            return 0;
        }
    }

    private <T> List<T> safeList(List<T> values) {
        return values == null ? Collections.emptyList() : values;
    }
}