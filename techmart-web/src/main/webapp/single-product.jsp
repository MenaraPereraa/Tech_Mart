<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ include file="header.jsp" %>

<div class="min-h-screen bg-gradient-to-b from-slate-50 to-slate-100 py-12 px-4 sm:px-6 lg:px-8">
    <div class="max-w-6xl mx-auto">
        <div class="flex items-center gap-2 text-sm text-slate-500 mb-6">
            <a href="${pageContext.request.contextPath}/all-products" class="hover:text-indigo-600 transition">Products</a>
            <i class="fas fa-chevron-right text-xs"></i>
            <span class="text-slate-700 font-medium">${product.title}</span>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-10 lg:gap-14">
            <div class="flex items-center justify-center">
                <div class="relative w-full bg-white rounded-3xl border border-slate-200/70 shadow-xl overflow-hidden">
                    <img src="${pageContext.request.contextPath}/uploads/products/${product.imagePath}"
                         alt="${product.title}"
                         class="w-full h-full object-cover transition-transform duration-500 group-hover:scale-110"
                         onerror="this.onerror=null; this.src='https://images.unsplash.com/photo-1518770660439-4636190af475?q=80&w=800';">
                </div>
            </div>

            <div class="space-y-7">
                <div>
                    <h1 class="text-4xl font-extrabold text-slate-900 leading-tight">${product.title}</h1>
                    <p class="text-3xl font-bold text-indigo-600 mt-3">LKR ${product.price}</p>
                </div>

                <div>
                    <h3 class="text-sm font-bold text-slate-500 uppercase tracking-wide mb-2">Description</h3>
                    <p class="text-slate-600 leading-relaxed">${product.description}</p>
                </div>

                <div class="bg-white p-5 rounded-2xl border border-slate-200 shadow-sm flex justify-between items-center">
                    <span class="flex items-center gap-2 font-semibold text-slate-700">
                        <i class="fas fa-box text-indigo-500"></i> Available Stock
                    </span>
                    <!-- FIXED: was ${p.id} / ${p.stock}
                         servlet, only "product" was. This rendered blank before. -->
                    <span id="stock-${product.id}" class="font-medium text-slate-700">
                        ${product.stock} units
                    </span>
                </div>

                <div>
                    <label class="text-sm font-bold text-slate-500 uppercase tracking-wide mb-2 block">Quantity</label>
                    <div class="flex items-center gap-4">
                        <button id="decreaseQty" type="button" class="w-12 h-12 bg-slate-100 hover:bg-slate-200 rounded-xl transition flex items-center justify-center text-slate-700">
                            <i class="fas fa-minus"></i>
                        </button>
                        <input type="number" id="quantity" value="1" min="1" max="${product.stock}" class="w-20 h-12 text-center border border-slate-200 rounded-xl font-bold text-xl text-slate-900 focus:outline-none focus:ring-2 focus:ring-indigo-400">
                        <button id="increaseQty" type="button" class="w-12 h-12 bg-slate-100 hover:bg-slate-200 rounded-xl transition flex items-center justify-center text-slate-700">
                            <i class="fas fa-plus"></i>
                        </button>
                    </div>
                </div>

                <button type="button" onclick="addToCart(${product.id})" class="w-full bg-slate-900 hover:bg-slate-800 text-white py-4 rounded-xl font-bold text-lg shadow-lg shadow-slate-200 transition active:scale-95 flex items-center justify-center gap-2">
                    <i class="fas fa-shopping-cart"></i> Add to Cart
                </button>

                <a href="${pageContext.request.contextPath}/all-products" class="block w-full text-center text-slate-600 border-2 border-slate-200 py-4 rounded-xl font-semibold hover:bg-slate-100 hover:border-slate-300 transition">
                    Back to Products
                </a>
            </div>
        </div>
    </div>
</div>

<div id="toastContainer" class="fixed bottom-6 right-6 z-[9999] space-y-3 pointer-events-none"></div>

<script>
    const isLoggedIn = ${not empty sessionScope.user};

    const qtyInput = document.getElementById('quantity');

    document.getElementById('increaseQty').addEventListener('click', () => {
        if (parseInt(qtyInput.value) < parseInt(qtyInput.max)) qtyInput.value = parseInt(qtyInput.value) + 1;
    });

    document.getElementById('decreaseQty').addEventListener('click', () => {
        if (parseInt(qtyInput.value) > 1) qtyInput.value = parseInt(qtyInput.value) - 1;
    });

    function showToast(message, type) {
        let container = document.getElementById('toastContainer');
        if (!container) {
            container = document.createElement('div');
            container.id = 'toastContainer';
            container.style.cssText = 'position:fixed;bottom:24px;right:24px;z-index:9999;display:flex;flex-direction:column;gap:12px;';
            document.body.appendChild(container);
        }

        const isError = type === 'error';
        const toast = document.createElement('div');
        toast.style.cssText = `
        display:flex;
        align-items:center;
        gap:10px;
        min-width:260px;
        max-width:360px;
        padding:14px 20px;
        border-radius:14px;
        background:${isError ? '#dc2626' : '#0f172a'};
        border:1px solid ${isError ? '#b91c1c' : 'rgba(99,102,241,0.3)'};
        color:#ffffff;
        font-size:14px;
        font-weight:500;
        font-family:'Inter', sans-serif;
        box-shadow:0 10px 30px rgba(0,0,0,0.25);
        opacity:1;
        transition:opacity 0.4s, transform 0.4s;
    `;
        toast.innerText = message;

        container.appendChild(toast);

        setTimeout(() => {
            toast.style.opacity = '0';
            toast.style.transform = 'translateX(20px)';
            setTimeout(() => toast.remove(), 400);
        }, 2200);
    }
    function performAddToCart(productId, qty) {
        const params = new URLSearchParams();
        params.append("action", "add");
        params.append("productId", productId);
        params.append("qty", qty);

        return fetch("${pageContext.request.contextPath}/CartServlet", {
            method: "POST",
            headers: { "Content-Type": "application/x-www-form-urlencoded" },
            body: params.toString()
        }).then(response => response.json());
    }

    function addToCart(productId) {
        const qty = qtyInput.value;

        if (!isLoggedIn) {
            sessionStorage.setItem('pendingCartAdd', JSON.stringify({ productId, qty }));

            showToast('Please sign in to add items to your cart', 'error');

            setTimeout(() => {
                const currentUrl = window.location.pathname + window.location.search;
                window.location.href = "${pageContext.request.contextPath}/SignIn.jsp?redirect=" + encodeURIComponent(currentUrl);
            }, 1500);

            return;
        }

        performAddToCart(productId, qty)
            .then(data => {
                if (data.success) {
                    window.location.href = "${pageContext.request.contextPath}/CartServlet?action=view";
                } else {
                    showToast("Error: " + data.message, 'error');
                }
            })
            .catch(error => console.error('Error:', error));
    }

    const socket = new WebSocket("ws://" + window.location.host + "/techmart/stock-updates");

    socket.onmessage = function(event) {
        const data = event.data.split(":"); // "productId:newStock"
        const pid = data[0];
        const newStock = data[1];

        const elements = document.querySelectorAll(`[id='stock-\${pid}']`);
        elements.forEach(el => {
            el.innerText = newStock + " units";
        });
    };
</script>
</body>
</html>
