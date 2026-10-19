<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ include file="header.jsp" %>

<div class="min-h-screen bg-slate-50 py-10 px-4 sm:px-6 lg:px-8">
    <div class="max-w-5xl mx-auto">

        <div class="mb-8">
            <div class="flex items-center gap-3 mb-1">
                <a href="${pageContext.request.contextPath}/cart.jsp"
                   class="text-slate-400 hover:text-indigo-600 transition text-sm font-medium inline-flex items-center gap-1.5">
                    <i class="fas fa-arrow-left text-xs"></i>Back to Cart
                </a>
            </div>
            <h1 class="text-3xl font-extrabold text-slate-900">Checkout</h1>
            <p class="text-slate-400 text-sm mt-1">Almost there — confirm where this is going.</p>
        </div>

        <div class="grid grid-cols-1 lg:grid-cols-3 gap-8">

            <div class="lg:col-span-2 space-y-6">

                <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-7">
                    <div class="flex items-center gap-2.5 mb-6">
                        <div class="w-8 h-8 rounded-lg bg-indigo-50 flex items-center justify-center flex-shrink-0">
                            <i class="fas fa-truck-fast text-indigo-600 text-xs"></i>
                        </div>
                        <h3 class="text-base font-bold text-slate-900">Shipping Details</h3>
                    </div>

                    <form id="checkoutForm" class="space-y-5">
                        <input type="hidden" name="payment" value="card">

                        <div class="grid grid-cols-1 sm:grid-cols-2 gap-5">
                            <div>
                                <label class="block text-xs font-semibold text-slate-600 uppercase tracking-wider mb-1.5">
                                    Full Name <span class="text-rose-500">*</span>
                                </label>
                                <div class="relative">
                                    <div class="absolute inset-y-0 left-0 pl-3.5 flex items-center text-slate-400">
                                        <i class="fas fa-user text-sm"></i>
                                    </div>
                                    <input type="text" name="name" required placeholder="John Doe"
                                           class="w-full pl-10 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:bg-white text-sm transition"/>
                                </div>
                            </div>
                            <div>
                                <label class="block text-xs font-semibold text-slate-600 uppercase tracking-wider mb-1.5">
                                    Phone Number <span class="text-rose-500">*</span>
                                </label>
                                <div class="relative">
                                    <div class="absolute inset-y-0 left-0 pl-3.5 flex items-center text-slate-400">
                                        <i class="fas fa-phone text-sm"></i>
                                    </div>
                                    <input type="tel" name="phone" required placeholder="07X XXX XXXX"
                                           class="w-full pl-10 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:bg-white text-sm transition"/>
                                </div>
                            </div>
                        </div>

                        <div>
                            <label class="block text-xs font-semibold text-slate-600 uppercase tracking-wider mb-1.5">
                                Email Address <span class="text-rose-500">*</span>
                            </label>
                            <div class="relative">
                                <div class="absolute inset-y-0 left-0 pl-3.5 flex items-center text-slate-400">
                                    <i class="fas fa-envelope text-sm"></i>
                                </div>
                                <input type="email" name="email" required value="${sessionScope.email}"
                                       placeholder="you@example.com"
                                       class="w-full pl-10 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:bg-white text-sm transition"/>
                            </div>
                        </div>

                        <div>
                            <label class="block text-xs font-semibold text-slate-600 uppercase tracking-wider mb-1.5">
                                Delivery Address <span class="text-rose-500">*</span>
                            </label>
                            <div class="relative">
                                <div class="absolute top-3 left-3.5 text-slate-400">
                                    <i class="fas fa-location-dot text-sm"></i>
                                </div>
                                <textarea name="address" required rows="3"
                                          placeholder="No. 123, Main Street, Colombo 01"
                                          class="w-full pl-10 pr-4 py-3 bg-slate-50 border border-slate-200 rounded-xl text-slate-900 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:bg-white text-sm transition resize-none"></textarea>
                            </div>
                        </div>
                    </form>
                </div>

                <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-7">
                    <div class="flex items-center gap-2.5 mb-5">
                        <div class="w-8 h-8 rounded-lg bg-indigo-50 flex items-center justify-center flex-shrink-0">
                            <i class="fas fa-credit-card text-indigo-600 text-xs"></i>
                        </div>
                        <h3 class="text-base font-bold text-slate-900">Payment Method</h3>
                    </div>
                    <div class="flex items-center justify-between p-4 rounded-xl border-2 border-indigo-500 bg-indigo-50/50">
                        <div class="flex items-center gap-3">
                            <i class="fas fa-credit-card text-indigo-600"></i>
                            <span class="text-sm font-semibold text-slate-900">Credit / Debit Card</span>
                        </div>
                        <i class="fas fa-circle-check text-indigo-600"></i>
                    </div>
                </div>
            </div>

            <div class="h-fit space-y-4">
                <div class="bg-white rounded-2xl border border-slate-100 shadow-sm p-7 sticky top-6">
                    <div class="flex items-center justify-between mb-5">
                        <h3 class="text-base font-bold text-slate-900">Order Summary</h3>
                        <a href="${pageContext.request.contextPath}/cart.jsp"
                           class="text-xs text-indigo-600 font-semibold hover:underline">Edit Cart</a>
                    </div>

                    <div class="space-y-3 mb-5 max-h-72 overflow-y-auto pr-1" id="cartItemsList">
                        <c:forEach var="entry" items="${cartBean.cartItems}">
                            <div class="hidden items-center gap-3 p-2 rounded-xl cart-item-row"
                                 data-id="${entry.key.id}"
                                 data-price="${entry.key.price}"
                                 data-qty="${entry.value}">
                                <input type="checkbox"
                                       class="item-checkbox w-4 h-4 accent-indigo-600 flex-shrink-0 rounded"
                                       value="${entry.key.id}"
                                       checked/>
                                <div class="w-11 h-11 bg-slate-100 rounded-xl overflow-hidden flex-shrink-0 border border-slate-200">
                                    <img src="${pageContext.request.contextPath}/uploads/products/${entry.key.imagePath}"
                                         alt="${entry.key.title}"
                                         class="w-full h-full object-cover"
                                         onerror="this.onerror=null;this.src='https://images.unsplash.com/photo-1518770660439-4636190af475?q=80&w=800';">
                                </div>
                                <div class="flex-grow min-w-0">
                                    <p class="font-semibold text-slate-900 text-sm truncate">${entry.key.title}</p>
                                    <p class="text-slate-400 text-xs">Qty: ${entry.value}</p>
                                </div>
                                <p class="font-bold text-slate-900 text-sm flex-shrink-0">
                                    LKR <fmt:formatNumber value="${entry.key.price * entry.value}" pattern="#,##0.00"/>
                                </p>
                            </div>
                        </c:forEach>
                    </div>

                    <div class="border-t border-slate-100 pt-4 space-y-2.5">
                        <div class="flex justify-between text-sm text-slate-500">
                            <span>Items (<span id="selectedCount">0</span>)</span>
                            <span class="font-medium text-slate-700" id="selectedTotal">LKR 0.00</span>
                        </div>
                        <div class="flex justify-between text-sm text-slate-500">
                            <span>Delivery</span>
                            <span class="font-semibold text-emerald-600">Free</span>
                        </div>
                    </div>

                    <div class="border-t border-slate-100 mt-4 pt-4 flex justify-between items-center">
                        <span class="font-bold text-slate-900">Total</span>
                        <span class="text-indigo-600 text-lg font-bold" id="grandTotal">LKR 0.00</span>
                    </div>

                    <button type="button" onclick="submitOrder()"
                            class="w-full mt-6 flex items-center justify-center gap-2 bg-indigo-600 hover:bg-indigo-700 text-white py-4 rounded-xl font-bold text-sm transition shadow-lg shadow-indigo-600/20">
                        <i class="fas fa-lock text-xs"></i> Confirm & Pay by Card
                    </button>

                    <a href="${pageContext.request.contextPath}/cart.jsp"
                       class="block text-center text-slate-400 hover:text-indigo-600 text-xs font-medium mt-4 transition">
                        <i class="fas fa-arrow-left text-[10px] mr-1"></i>Continue Shopping
                    </a>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    const savedSelection = sessionStorage.getItem('selectedCartItems');
    if (!savedSelection) {
        window.location.href = "${pageContext.request.contextPath}/cart.jsp";
    }

    const selectedIds = JSON.parse(savedSelection || '[]');
    sessionStorage.removeItem('selectedCartItems');

    document.querySelectorAll('.cart-item-row').forEach(row => {
        if (selectedIds.includes(row.dataset.id)) {
            row.classList.remove('hidden');
            row.classList.add('flex');
        } else {
            const cb = row.querySelector('.item-checkbox');
            if (cb) cb.checked = false;
        }
    });

    function updateSummary() {
        let total = 0, count = 0;
        document.querySelectorAll('.cart-item-row:not(.hidden)').forEach(row => {
            total += (parseFloat(row.dataset.price) || 0) * (parseInt(row.dataset.qty) || 0);
            count += parseInt(row.dataset.qty) || 0;
        });
        document.getElementById('selectedCount').innerText = count;
        const fmt = 'LKR ' + total.toLocaleString('en-US', {minimumFractionDigits:2, maximumFractionDigits:2});
        document.getElementById('selectedTotal').innerText = fmt;
        document.getElementById('grandTotal').innerText    = fmt;
    }

    updateSummary();

    function submitOrder() {
        const form = document.getElementById('checkoutForm');
        if (!form.checkValidity()) {
            form.reportValidity();
            return;
        }

        const visibleRows = [...document.querySelectorAll('.cart-item-row:not(.hidden)')];
        if (visibleRows.length === 0) {
            showToast('No items selected.');
            return;
        }

        const btn = document.querySelector('button[onclick="submitOrder()"]');
        btn.disabled = true;
        btn.innerText = 'Processing...';

        const params = new URLSearchParams(new FormData(form));
        visibleRows.forEach(row => params.append('selectedProducts', row.dataset.id));

        fetch("${pageContext.request.contextPath}/PlaceOrderServlet", {
            method: "POST",
            headers: {"Content-Type": "application/x-www-form-urlencoded"},
            body: params.toString()
        })
            .then(res => res.json())
            .then(data => {
                if (data.success) {
                    redirectToPayHere(data);
                } else {
                    btn.disabled = false;
                    btn.innerHTML = '<i class="fas fa-lock text-xs"></i> Confirm & Pay by Card';
                    showToast(data.message);
                }
            })
            .catch(() => {
                btn.disabled = false;
                btn.innerHTML = '<i class="fas fa-lock text-xs"></i> Confirm & Pay by Card';
                showToast("Something went wrong.");
            });
    }

    function redirectToPayHere(data) {
        const payForm = document.createElement('form');
        payForm.method = 'POST';
        payForm.action = 'https://sandbox.payhere.lk/pay/checkout';

        const fields = {
            "merchant_id": "1231571",
            "return_url":  "http://localhost:8080/techmart/order-success",
            "notify_url":  "https://301c-112-134-175-41.ngrok-free.app/techmart/payhere-notify",
            "cancel_url":  "http://localhost:8080/techmart/placeOrder.jsp",
            "order_id":    data.orderId,
            "items":       "TechMart Order",
            "amount":      data.amount,
            "hash":        data.hash,
            "currency":    "LKR",
            "first_name":  document.querySelector('input[name="name"]').value,
            "last_name":   "Customer",
            "email":       document.querySelector('input[name="email"]').value,
            "phone":       document.querySelector('input[name="phone"]').value,
            "address":     document.querySelector('textarea[name="address"]').value,
            "city":        "Colombo",
            "country":     "Sri Lanka"
        };

        for (const key in fields) {
            const input = document.createElement('input');
            input.type  = 'hidden';
            input.name  = key;
            input.value = fields[key];
            payForm.appendChild(input);
        }

        document.body.appendChild(payForm);
        payForm.submit();
    }

    function showToast(message) {
        const toast = document.createElement('div');
        toast.className = 'fixed bottom-6 right-6 z-50 bg-red-600 text-white px-5 py-3.5 rounded-2xl shadow-2xl text-sm font-semibold flex items-center gap-2';
        toast.innerHTML = '<i class="fas fa-exclamation-circle"></i> ' + message;
        document.body.appendChild(toast);
        setTimeout(() => {
            toast.style.opacity = '0';
            toast.style.transition = 'opacity 0.3s';
            setTimeout(() => toast.remove(), 300);
        }, 4000);
    }
</script>
</body>
</html>
