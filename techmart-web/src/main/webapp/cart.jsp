<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="header.jsp" %>

<div class="min-h-screen bg-slate-50 py-10 px-4 sm:px-6 lg:px-8">
    <div class="max-w-6xl mx-auto">
        <div class="mb-8">
            <h1 class="text-3xl font-extrabold text-slate-900">Shopping Cart</h1>
            <p class="text-slate-500 mt-1">
                <c:choose>
                    <c:when test="${empty cartItemsList || cartTotalItems == 0}">Your cart is empty</c:when>
                    <c:otherwise>${cartTotalItems} item(s) in your cart</c:otherwise>
                </c:choose>
            </p>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">

            <div class="lg:col-span-2 space-y-4">
                <c:choose>
                    <c:when test="${empty cartItemsList || cartTotalItems == 0}">
                        <div class="bg-white rounded-3xl border border-dashed border-slate-200 p-16 text-center shadow-sm">
                            <div class="w-20 h-20 bg-indigo-50 rounded-full flex items-center justify-center mx-auto mb-5">
                                <i class="fas fa-cart-shopping text-3xl text-indigo-400"></i>
                            </div>
                            <h3 class="text-xl font-bold text-slate-800 mb-2">Your cart is empty</h3>
                            <p class="text-slate-400 mb-6 text-sm">Looks like you haven't added anything yet.</p>
                            <a href="${pageContext.request.contextPath}/all-products"
                               class="inline-flex bg-indigo-600 hover:bg-indigo-700 text-white px-6 py-3 rounded-xl font-semibold text-sm transition">
                                Browse Products
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>

                        <div class="flex items-center justify-between px-1 pb-1">
                            <label class="flex items-center gap-2.5 cursor-pointer select-none">
                                <input type="checkbox" id="selectAll"
                                       class="w-4 h-4 accent-indigo-600 rounded cursor-pointer"
                                       checked onchange="toggleAll(this.checked)"/>
                                <span class="text-sm font-semibold text-slate-700">Select All</span>
                            </label>
                            <button onclick="updateCart(0, 0, 'clear')"
                                    class="text-sm text-slate-400 hover:text-rose-500 transition">
                                Clear all items
                            </button>
                        </div>

                        <c:forEach var="entry" items="${cartItemsList}">
                            <div class="flex items-center gap-4 bg-white p-5 rounded-2xl shadow-sm border border-slate-100 hover:shadow-md transition cart-row"
                                 data-id="${entry.key.id}"
                                 data-price="${entry.key.price}"
                                 data-qty="${entry.value}">

                                <input type="checkbox"
                                       class="item-cb w-4 h-4 accent-indigo-600 rounded cursor-pointer flex-shrink-0"
                                       value="${entry.key.id}"
                                       checked
                                       onchange="onCheck()"/>

                                <div class="w-20 h-20 bg-slate-100 rounded-xl overflow-hidden flex-shrink-0 border border-slate-200">
                                    <img src="${pageContext.request.contextPath}/uploads/products/${entry.key.imagePath}"
                                         alt="${entry.key.title}"
                                         class="w-full h-full object-cover"
                                         onerror="this.onerror=null;this.src='https://images.unsplash.com/photo-1518770660439-4636190af475?q=80&w=800';">
                                </div>

                                <div class="flex-grow min-w-0">
                                    <h3 class="font-bold text-slate-900 text-base truncate">${entry.key.title}</h3>
                                    <p class="text-indigo-600 font-bold text-lg mt-0.5">
                                        LKR <fmt:formatNumber value="${entry.key.price}" pattern="#,##0.00"/>
                                    </p>
                                    <p class="text-xs text-slate-400 mt-0.5">
                                        Subtotal: LKR <fmt:formatNumber value="${entry.key.price * entry.value}" pattern="#,##0.00"/>
                                    </p>
                                </div>

                                <div class="flex items-center gap-2 bg-slate-50 rounded-xl border border-slate-200 p-1 flex-shrink-0">
                                    <button onclick="updateCart(${entry.key.id}, ${entry.value - 1})"
                                            class="w-8 h-8 bg-white hover:bg-indigo-50 rounded-lg shadow-sm border border-slate-200 font-bold text-slate-600 transition"
                                        ${entry.value <= 1 ? 'disabled' : ''}>−
                                    </button>
                                    <span class="w-10 text-center font-bold text-slate-900">${entry.value}</span>
                                    <button onclick="updateCart(${entry.key.id}, ${entry.value + 1})"
                                            class="w-8 h-8 bg-white hover:bg-indigo-50 rounded-lg shadow-sm border border-slate-200 font-bold text-slate-600 transition">+
                                    </button>
                                </div>

                                <button onclick="updateCart(${entry.key.id}, 0)"
                                        class="w-9 h-9 flex items-center justify-center rounded-xl text-slate-300 hover:text-rose-500 hover:bg-rose-50 border border-transparent hover:border-rose-200 transition flex-shrink-0">
                                    <i class="fas fa-trash-can"></i>
                                </button>
                            </div>
                        </c:forEach>

                    </c:otherwise>
                </c:choose>
            </div>

            <div class="h-fit">
                <div class="bg-white rounded-3xl border border-slate-100 shadow-sm p-7 sticky top-6">
                    <h2 class="text-lg font-bold text-slate-900 mb-6">Order Summary</h2>

                    <div class="space-y-3 mb-6">
                        <div class="flex justify-between text-sm text-slate-500">
                            <span>Selected (<span id="selCount">0</span> items)</span>
                            <span class="font-medium text-slate-700" id="selSubtotal">LKR 0.00</span>
                        </div>
                        <div class="border-t pt-3 flex justify-between font-bold text-slate-900">
                            <span>Total</span>
                            <span class="text-indigo-600" id="selTotal">LKR 0.00</span>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${not empty cartTotalItems && cartTotalItems > 0}">
                            <button onclick="proceedToCheckout()"
                                    class="flex items-center justify-center w-full bg-indigo-600 hover:bg-indigo-700 disabled:bg-slate-200 disabled:text-slate-400 text-white py-3.5 rounded-xl font-bold text-sm transition"
                                    id="checkoutBtn">
                                Proceed to Checkout
                            </button>
                            <p id="noSelMsg" class="hidden text-xs text-rose-500 text-center mt-2">
                                Please select at least one item.
                            </p>
                        </c:when>
                        <c:otherwise>
                            <button disabled
                                    class="w-full bg-slate-100 text-slate-400 py-3.5 rounded-xl font-bold text-sm cursor-not-allowed">
                                Cart is Empty
                            </button>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    function recalc() {
        let count = 0, total = 0;
        document.querySelectorAll('.cart-row').forEach(row => {
            const cb = row.querySelector('.item-cb');
            if (cb && cb.checked) {
                count += parseInt(row.dataset.qty) || 0;
                total += (parseFloat(row.dataset.price) || 0) * (parseInt(row.dataset.qty) || 0);
            }
        });
        document.getElementById('selCount').innerText    = count;
        const fmt = 'LKR ' + total.toLocaleString('en-US', {minimumFractionDigits:2, maximumFractionDigits:2});
        document.getElementById('selSubtotal').innerText = fmt;
        document.getElementById('selTotal').innerText    = fmt;

        const all  = document.querySelectorAll('.item-cb').length;
        const chkd = document.querySelectorAll('.item-cb:checked').length;
        const sa   = document.getElementById('selectAll');
        if (sa) sa.checked = all === chkd;

        document.getElementById('noSelMsg')?.classList.add('hidden');
    }

    function onCheck()       { recalc(); }
    function toggleAll(v)    { document.querySelectorAll('.item-cb').forEach(cb => cb.checked = v); recalc(); }

    function proceedToCheckout() {
        const selected = [...document.querySelectorAll('.item-cb:checked')];
        if (selected.length === 0) {
            document.getElementById('noSelMsg')?.classList.remove('hidden');
            return;
        }
        sessionStorage.setItem('selectedCartItems', JSON.stringify(selected.map(cb => cb.value)));
        window.location.href = "${pageContext.request.contextPath}/placeOrder.jsp";
    }

    function updateCart(productId, qty, actionType) {
        const params = new URLSearchParams();
        const action = actionType === "clear" ? "clear" : (qty <= 0 ? "remove" : "update");
        params.append("action", action);
        if (productId > 0) params.append("productId", productId);
        if (qty > 0)       params.append("qty", qty);

        fetch("${pageContext.request.contextPath}/CartServlet", {
            method: "POST",
            headers: {"Content-Type": "application/x-www-form-urlencoded"},
            body: params.toString()
        })
            .then(r => r.json())
            .then(d => { if (d.success) location.reload(); else alert("Error: " + d.message); });
    }

    recalc();
</script>
</body>
</html>
