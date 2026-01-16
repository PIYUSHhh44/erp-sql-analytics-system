// ===============================
// GLOBAL RESULT HANDLER (REQUIRED)
// ===============================
function setResult(content) {
    const box = document.getElementById("transactionResult");
    if (!box) {
        console.error("transactionResult div not found");
        return;
    }
    box.innerHTML = content;
}



function getLastPurchase() {
    const customerId = document.getElementById("customerId").value;

    if (!customerId) {
        setResult("❌ Please enter Customer ID");
        return;
    }

    setResult("Loading...");

    fetch(`http://127.0.0.1:5000/customer-last-purchase?customer_id=${customerId}`)
        .then(res => {
            if (!res.ok) return res.json().then(err => { throw err; });
            return res.json();
        })
        .then(data => {
            setResult(`
                <table>
                    <tr><th>SalesOrderID</th><td>${data.SalesOrderID}</td></tr>
                    <tr><th>OrderDate</th><td>${data.OrderDate}</td></tr>
                    <tr><th>TotalDue</th><td>${data.TotalDue}</td></tr>
                </table>
            `);
        })
        .catch(err => {
            setResult(err.message || JSON.stringify(err));
        });
}



function updateProductPrice() {
    const productId = document.getElementById("productId").value;
    const newPrice = document.getElementById("newPrice").value;
    const resultBox = document.getElementById("transactionResult");

    resultBox.innerHTML = "Updating...";

    if (!productId || !newPrice) {
        resultBox.innerHTML = `<span class="error">Product ID and New Price are required</span>`;
        return;
    }

    fetch(`http://127.0.0.1:5000/update-product-price?product_id=${productId}&new_price=${newPrice}`)
        .then(res => {
            if (!res.ok) {
                return res.json().then(err => { throw err; });
            }
            return res.json();
        })
        .then(data => {
            resultBox.innerHTML = `
                <span class="success">✔ ${data.message}</span><br><br>
                <b>Product ID:</b> ${data.ProductID}<br>
                <b>New Price:</b> ${data.NewPrice}
            `;
        })
        .catch(err => {
            resultBox.innerHTML = `<span class="error">${err.error || "Update failed"}</span>`;
        });
}



function getSupplierSummary() {
    const vendorId = document.getElementById("vendorId").value;
    const resultBox = document.getElementById("supplierResult");

    resultBox.innerHTML = "Loading...";

    if (!vendorId) {
        resultBox.innerHTML = "Please enter Vendor ID";
        return;
    }

    fetch(`http://127.0.0.1:5000/supplier-purchase-summary?vendor_id=${vendorId}`)
        .then(response => {
            if (!response.ok) {
                return response.json().then(err => { throw err; });
            }
            return response.json();
        })
        .then(data => {
            if (!Array.isArray(data) || data.length === 0) {
                resultBox.innerHTML = "No data found";
                return;
            }

            let table = "<table><tr>";
            Object.keys(data[0]).forEach(col => {
                table += `<th>${col}</th>`;
            });
            table += "</tr>";

            data.forEach(row => {
                table += "<tr>";
                Object.values(row).forEach(value => {
                    table += `<td>${value}</td>`;
                });
                table += "</tr>";
            });

            table += "</table>";
            resultBox.innerHTML = table;
        })
        .catch(err => {
            resultBox.innerHTML = err.message || JSON.stringify(err);
        });
}


function onReportChange() {
    const report = document.getElementById("reportSelect").value;
    const inputsDiv = document.getElementById("reportInputs");
    const resultBox = document.getElementById("reportResult");

    inputsDiv.innerHTML = "";
    resultBox.innerHTML = "";

    if (report === "supplier") {
        inputsDiv.innerHTML = `
            <label>Vendor ID:</label>
            <input type="number" id="vendorIdReport" placeholder="Enter Vendor ID">
        `;
    }

    if (report === "employee") {
        inputsDiv.innerHTML = `
            <label>Employee ID:</label>
            <input type="number" id="employeeIdReport" placeholder="Enter Employee ID">
        `;
    }
}


function loadReport() {
    const report = document.getElementById("reportSelect").value;
    const resultBox = document.getElementById("reportResult");

    resultBox.innerHTML = "Loading...";

    let url = "";

    if (report === "supplier") {
        const vendorId = document.getElementById("vendorIdReport").value;
        if (!vendorId) {
            resultBox.innerHTML = "Vendor ID is required";
            return;
        }
        url = `http://127.0.0.1:5000/supplier-purchase-summary?vendor_id=${vendorId}`;
    }

    if (report === "employee") {
        const employeeId = document.getElementById("employeeIdReport").value;
        if (!employeeId) {
            resultBox.innerHTML = "Employee ID is required";
            return;
        }
        url = `http://127.0.0.1:5000/employee-performance?employee_id=${employeeId}`;
    }

    if (!url) {
        resultBox.innerHTML = "Please select a report";
        return;
    }

    fetch(url)
        .then(res => {
            if (!res.ok) {
                return res.json().then(err => { throw err; });
            }
            return res.json();
        })
        .then(data => {

            // SINGLE ROW OBJECT
            if (!Array.isArray(data)) {
                let table = "<table>";
                Object.entries(data).forEach(([key, value]) => {
                    table += `
                        <tr>
                            <th>${key}</th>
                            <td>${value}</td>
                        </tr>
                    `;
                });
                table += "</table>";
                resultBox.innerHTML = table;
                return;
            }

            // MULTI ROW ARRAY
            if (data.length === 0) {
                resultBox.innerHTML = "No data found";
                return;
            }

            let table = "<table><tr>";
            Object.keys(data[0]).forEach(col => {
                table += `<th>${col}</th>`;
            });
            table += "</tr>";

            data.forEach(row => {
                table += "<tr>";
                Object.values(row).forEach(value => {
                    table += `<td>${value}</td>`;
                });
                table += "</tr>";
            });

            table += "</table>";
            resultBox.innerHTML = table;
        })
        .catch(err => {
            resultBox.innerHTML = err.message || JSON.stringify(err);
        });
}

function loadSimpleReport() {
    const report = document.getElementById("reportSelect").value;
    const resultBox = document.getElementById("reportResult");

    if (!report) {
        resultBox.innerHTML = "Please select a report";
        return;
    }

    resultBox.innerHTML = "Loading...";

    const reportMap = {
        monthly_sales: "/reports/monthly-sales",
        top_customers: "/reports/top-customers",
        product_profit: "/reports/product-profitability",
        salesperson_perf: "/reports/salesperson-performance"
    };

    fetch(`http://127.0.0.1:5000${reportMap[report]}`)
        .then(res => {
            if (!res.ok) {
                return res.json().then(err => { throw err; });
            }
            return res.json();
        })
        .then(data => {
            if (!Array.isArray(data) || data.length === 0) {
                resultBox.innerHTML = "No data found";
                return;
            }

            let table = "<table><tr>";
            Object.keys(data[0]).forEach(col => {
                table += `<th>${col}</th>`;
            });
            table += "</tr>";

            data.forEach(row => {
                table += "<tr>";
                Object.values(row).forEach(value => {
                    table += `<td>${value}</td>`;
                });
                table += "</tr>";
            });

            table += "</table>";
            resultBox.innerHTML = table;
        })
        .catch(err => {
            resultBox.innerHTML = err.message || JSON.stringify(err);
        });
}


function loadAnalyticalReport() {
    const report = document.getElementById("reportSelect").value;
    const resultBox = document.getElementById("reportResult");

    if (!report) {
        resultBox.innerHTML = "Please select a report";
        return;
    }

    resultBox.innerHTML = "Loading...";

    fetch(`http://127.0.0.1:5000/reports/${report}`)
        .then(res => {
            if (!res.ok) {
                return res.json().then(err => { throw err; });
            }
            return res.json();
        })
        .then(data => {
            if (!Array.isArray(data) || data.length === 0) {
                resultBox.innerHTML = "No data found";
                return;
            }

            let table = "<table><tr>";
            Object.keys(data[0]).forEach(col => {
                table += `<th>${col}</th>`;
            });
            table += "</tr>";

            data.forEach(row => {
                table += "<tr>";
                Object.values(row).forEach(val => {
                    table += `<td>${val}</td>`;
                });
                table += "</tr>";
            });

            table += "</table>";
            resultBox.innerHTML = table;
        })
        .catch(err => {
            resultBox.innerHTML = err.message || JSON.stringify(err);
        });
}

function loadTransactionForm() {
    const type = document.getElementById("transactionSelect").value;
    const formBox = document.getElementById("transactionForm");
    const resultBox = document.getElementById("transactionResult");

    formBox.innerHTML = "";
    resultBox.innerHTML = "";

    if (!type) return;

    const forms = {
        update_price: `
            <label>Product ID:</label>
            <input type="number" id="productId">
            <label>New Price:</label>
            <input type="number" id="newPrice" step="0.01">
            <button onclick="updateProductPrice()">Update</button>
        `,

        reorder_inventory: `
            <label>Product ID:</label>
            <input type="number" id="productId">
            <label>Quantity:</label>
            <input type="number" id="quantity">
            <button onclick="reorderInventory()">Reorder</button>
        `,

        cancel_order: `
            <label>Sales Order ID:</label>
            <input type="number" id="salesOrderId">
            <button onclick="cancelSalesOrder()">Cancel Order</button>
        `,

        deactivate_product: `
            <label>Product ID:</label>
            <input type="number" id="productId">
            <button onclick="deactivateProduct()">Deactivate</button>
        `,

        customer_last_purchase: `
            <label>Customer ID:</label>
            <input type="number" id="customerId">
            <button onclick="getLastPurchase()">Get Last Purchase</button>
        `,

        employee_performance: `
            <label>Employee ID:</label>
            <input type="number" id="employeeId">
            <button onclick="getEmployeePerformance()">Get Performance</button>
        `,

        supplier_summary: `
            <label>Vendor ID:</label>
            <input type="number" id="vendorId">
            <button onclick="getSupplierSummary()">Get Summary</button>
        `,

        inventory_reorder_plan: `
            <label>Reorder Level:</label>
            <input type="number" id="reorderLevel">
            <label>Reorder Quantity:</label>
            <input type="number" id="reorderQty">
            <button onclick="getInventoryReorderPlan()">Generate Plan</button>
        `
    };

    formBox.innerHTML = forms[type];
}


function getEmployeePerformance() {
    const id = document.getElementById("employeeId").value;
    const box = document.getElementById("transactionResult");

    fetch(`http://127.0.0.1:5000/employee-performance?employee_id=${id}`)
        .then(res => res.json())
        .then(data => {
            let table = "<table>";
            Object.entries(data).forEach(([k, v]) => {
                table += `<tr><th>${k}</th><td>${v}</td></tr>`;
            });
            table += "</table>";
            box.innerHTML = table;
        });
}

function reorderInventory() {
    const pid = document.getElementById("productId").value;
    const qty = document.getElementById("quantity").value;
    const box = document.getElementById("transactionResult");

    fetch(`http://127.0.0.1:5000/reorder-inventory?product_id=${pid}&quantity=${qty}`)
        .then(res => res.json())
        .then(data => box.innerHTML = "✔ Inventory reordered");
}

function cancelSalesOrder() {
    const id = document.getElementById("salesOrderId").value;
    const box = document.getElementById("transactionResult");

    fetch(`http://127.0.0.1:5000/cancel-sales-order?sales_order_id=${id}`)
        .then(res => res.json())
        .then(() => box.innerHTML = "✔ Order cancelled");
}

function deactivateProduct() {
    const id = document.getElementById("productId").value;
    const box = document.getElementById("transactionResult");

    fetch(`http://127.0.0.1:5000/deactivate-product?product_id=${id}`)
        .then(res => res.json())
        .then(() => box.innerHTML = "✔ Product deactivated");
}

function getInventoryReorderPlan() {
    const level = document.getElementById("reorderLevel").value;
    const qty = document.getElementById("reorderQty").value;
    const box = document.getElementById("transactionResult");

    fetch(`http://127.0.0.1:5000/inventory-reorder-plan?reorder_level=${level}&reorder_qty=${qty}`)
        .then(res => res.json())
        .then(data => {
            let table = "<table><tr>";
            Object.keys(data[0]).forEach(c => table += `<th>${c}</th>`);
            table += "</tr>";
            data.forEach(r => {
                table += "<tr>";
                Object.values(r).forEach(v => table += `<td>${v}</td>`);
                table += "</tr>";
            });
            table += "</table>";
            box.innerHTML = table;
        });
}
