<%@ page contentType="text/html;charset=UTF-8" language="java" isELIgnored="false" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>NFR Metrics — TechMart Admin</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link rel="preconnect" href="https://fonts.googleapis.com"/>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet"/>
</head>
<body class="bg-slate-50 text-slate-800" style="font-family: 'Inter', sans-serif;">

<jsp:include page="sidebar.jsp"/>

<main class="ml-64 min-h-screen p-8">

    <div class="flex items-center justify-between mb-8">
        <div>
            <p class="text-xs font-bold text-indigo-600 uppercase tracking-widest mb-1">Monitoring</p>
            <h1 class="text-2xl font-bold text-slate-900">NFR Metrics</h1>
            <p class="text-slate-500 text-sm mt-1">Live telemetry of JVM resources and EJB container performance.</p>
        </div>
        <div class="flex items-center gap-2 bg-green-50 border border-green-200 text-green-700 px-4 py-2.5 rounded-xl text-xs font-bold animate-pulse">
            <span class="relative flex h-2 w-2">
                <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-green-400 opacity-75"></span>
                <span class="relative inline-flex rounded-full h-2 w-2 bg-green-500"></span>
            </span>
            Live Connection
        </div>
    </div>

    <div class="grid grid-cols-1 md:grid-cols-3 gap-5 mb-8">

        <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
            <div class="flex items-center justify-between mb-4">
                <div class="flex items-center gap-2">
                    <div class="w-8 h-8 bg-indigo-100 rounded-xl flex items-center justify-center">
                        <svg class="w-4 h-4 text-indigo-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 3H5a2 2 0 00-2 2v4m6-6h10a2 2 0 012 2v4M9 3v18m0 0h10a2 2 0 002-2V9M9 21H5a2 2 0 01-2-2V9m0 0h18"/>
                        </svg>
                    </div>
                    <p class="text-xs font-bold text-slate-500 uppercase tracking-wider">CPU Usage</p>
                </div>
                <span id="cpuTrend" class="text-xs font-bold px-2 py-0.5 rounded-full bg-slate-100 text-slate-500">—</span>
            </div>
            <p class="text-4xl font-black text-slate-900 mb-3">
                <span id="cpuVal">0.0</span><span class="text-xl font-bold text-slate-400">%</span>
            </p>
            <div class="w-full bg-slate-100 rounded-full h-2 overflow-hidden">
                <div id="cpuBar" class="bg-indigo-600 h-2 rounded-full transition-all duration-1000" style="width: 0%"></div>
            </div>
            <p class="text-xs text-slate-400 mt-2">Processor utilisation</p>
        </div>

        <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
            <div class="flex items-center gap-2 mb-4">
                <div class="w-8 h-8 bg-green-100 rounded-xl flex items-center justify-center">
                    <svg class="w-4 h-4 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 10h16M4 14h16M4 18h16"/>
                    </svg>
                </div>
                <p class="text-xs font-bold text-slate-500 uppercase tracking-wider">Thread Concurrency</p>
            </div>
            <p class="text-4xl font-black text-slate-900 mb-1" id="threadVal">0</p>
            <p class="text-xs text-slate-400 mb-3">Active threads</p>
            <div class="flex items-center gap-2 bg-green-50 rounded-xl px-3 py-2 border border-green-100">
                <svg class="w-3.5 h-3.5 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 7h8m0 0v8m0-8l-8 8-4-4-6 6"/>
                </svg>
                <p class="text-xs font-bold text-green-700">Peak: <span id="peakThreadVal">0</span> threads</p>
            </div>
        </div>

        <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-6">
            <div class="flex items-center gap-2 mb-4">
                <div class="w-8 h-8 bg-amber-100 rounded-xl flex items-center justify-center">
                    <svg class="w-4 h-4 text-amber-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 7v10c0 2.21 3.582 4 8 4s8-1.79 8-4V7M4 7c0 2.21 3.582 4 8 4s8-1.79 8-4M4 7c0-2.21 3.582-4 8-4s8 1.79 8 4"/>
                    </svg>
                </div>
                <p class="text-xs font-bold text-slate-500 uppercase tracking-wider">JVM Heap Memory</p>
            </div>
            <div class="flex items-end justify-between mb-3">
                <p class="text-4xl font-black text-slate-900">
                    <span id="heapVal">0.0</span><span class="text-lg font-normal text-slate-400"> MB</span>
                </p>
                <p class="text-xs text-slate-400 font-medium">Max: <span id="maxHeapVal" class="font-bold text-slate-600">0.0</span> MB</p>
            </div>
            <div class="w-full bg-slate-100 rounded-full h-2 overflow-hidden">
                <div id="heapBar" class="bg-amber-500 h-2 rounded-full transition-all duration-1000" style="width: 0%"></div>
            </div>
            <p class="text-xs text-slate-400 mt-2" id="heapPct">0% of max heap used</p>
        </div>

    </div>

    <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-7 mb-6">
        <div class="flex items-center justify-between mb-6 pb-5 border-b border-slate-100">
            <div>
                <h2 class="font-bold text-slate-900">Real-Time Resource Utilisation</h2>
                <p class="text-xs text-slate-400 mt-0.5">Updates every 5 seconds</p>
            </div>
            <div class="flex items-center gap-4 text-xs font-semibold">
                <div class="flex items-center gap-1.5">
                    <span class="w-3 h-3 rounded-full bg-indigo-600"></span>
                    <span class="text-slate-500">CPU %</span>
                </div>
                <div class="flex items-center gap-1.5">
                    <span class="w-3 h-3 rounded-full bg-green-500"></span>
                    <span class="text-slate-500">Threads</span>
                </div>
            </div>
        </div>
        <div style="height: 280px;">
            <canvas id="nfrLiveChart"></canvas>
        </div>
    </div>

    <div class="grid grid-cols-1 md:grid-cols-3 gap-5">
        <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-5">
            <p class="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3">Last Updated</p>
            <p class="text-lg font-bold text-slate-900" id="lastUpdated">—</p>
            <p class="text-xs text-slate-400 mt-1">Auto-refreshes every 5s</p>
        </div>
        <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-5">
            <p class="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3">Data Points</p>
            <p class="text-lg font-bold text-slate-900" id="dataPoints">0</p>
            <p class="text-xs text-slate-400 mt-1">Samples collected this session</p>
        </div>
        <div class="bg-white rounded-2xl border border-slate-200 shadow-sm p-5">
            <p class="text-xs font-bold text-slate-400 uppercase tracking-wider mb-3">Connection</p>
            <div class="flex items-center gap-2">
                <span class="relative flex h-2.5 w-2.5">
                    <span class="animate-ping absolute inline-flex h-full w-full rounded-full bg-green-400 opacity-75"></span>
                    <span class="relative inline-flex rounded-full h-2.5 w-2.5 bg-green-500"></span>
                </span>
                <p class="text-lg font-bold text-green-600">Active</p>
            </div>
            <p class="text-xs text-slate-400 mt-1">Servlet API streaming</p>
        </div>
    </div>

</main>

<script>
    let dataPointCount = 0;

    const ctx = document.getElementById('nfrLiveChart').getContext('2d');
    const liveChart = new Chart(ctx, {
        type: 'line',
        data: {
            labels: [],
            datasets: [
                {
                    label: 'CPU Usage (%)',
                    borderColor: '#4f46e5',
                    backgroundColor: 'rgba(79, 70, 229, 0.08)',
                    data: [],
                    tension: 0.4,
                    fill: true,
                    pointBackgroundColor: '#4f46e5',
                    pointRadius: 3,
                    pointHoverRadius: 5,
                    borderWidth: 2
                },
                {
                    label: 'Active Threads',
                    borderColor: '#10b981',
                    backgroundColor: 'rgba(16, 185, 129, 0.08)',
                    data: [],
                    tension: 0.4,
                    fill: true,
                    pointBackgroundColor: '#10b981',
                    pointRadius: 3,
                    pointHoverRadius: 5,
                    borderWidth: 2
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false }
            },
            scales: {
                y: {
                    beginAtZero: true,
                    grid: { color: 'rgba(0,0,0,0.04)' },
                    ticks: { color: '#94a3b8', font: { size: 11 } }
                },
                x: {
                    grid: { display: false },
                    ticks: { color: '#94a3b8', font: { size: 11 } }
                }
            },
            animation: { duration: 600 }
        }
    });

    function updateNFRMetrics() {
        fetch('${pageContext.request.contextPath}/admin/api/nfr-metrics')
            .then(r => r.json())
            .then(data => {
                document.getElementById('cpuVal').innerText = data.cpuUsage.toFixed(1);
                document.getElementById('cpuBar').style.width = data.cpuUsage + '%';
                document.getElementById('cpuBar').className = 'h-2 rounded-full transition-all duration-1000 ' +
                    (data.cpuUsage > 80 ? 'bg-red-500' : data.cpuUsage > 50 ? 'bg-amber-500' : 'bg-indigo-600');
                document.getElementById('cpuTrend').innerText = data.cpuUsage > 80 ? 'High' : data.cpuUsage > 50 ? 'Medium' : 'Normal';
                document.getElementById('cpuTrend').className = 'text-xs font-bold px-2 py-0.5 rounded-full ' +
                    (data.cpuUsage > 80 ? 'bg-red-100 text-red-600' : data.cpuUsage > 50 ? 'bg-amber-100 text-amber-600' : 'bg-green-100 text-green-600');

                document.getElementById('threadVal').innerText = data.activeThreads;
                document.getElementById('peakThreadVal').innerText = data.peakThreads;

                document.getElementById('heapVal').innerText = data.usedHeap.toFixed(1);
                document.getElementById('maxHeapVal').innerText = data.maxHeap.toFixed(1);
                document.getElementById('heapBar').style.width = data.heapPercent + '%';
                document.getElementById('heapPct').innerText = data.heapPercent.toFixed(1) + '% of max heap used';

                const now = new Date();
                const time = now.getHours() + ':' + String(now.getMinutes()).padStart(2, '0') + ':' + String(now.getSeconds()).padStart(2, '0');
                document.getElementById('lastUpdated').innerText = time;

                liveChart.data.labels.push(time);
                liveChart.data.datasets[0].data.push(data.cpuUsage);
                liveChart.data.datasets[1].data.push(data.activeThreads);

                if (liveChart.data.labels.length > 15) {
                    liveChart.data.labels.shift();
                    liveChart.data.datasets[0].data.shift();
                    liveChart.data.datasets[1].data.shift();
                }

                liveChart.update();
                dataPointCount++;
                document.getElementById('dataPoints').innerText = dataPointCount;
            })
            .catch(err => console.error('NFR fetch error:', err));
    }

    updateNFRMetrics();
    setInterval(updateNFRMetrics, 5000);
</script>

</body>
</html>