from flask import Flask, jsonify, request
from flask_cors import CORS
from db import get_connection

app = Flask(__name__)
CORS(app)

@app.route("/")
def home():
    return jsonify({"status": "ERP Backend Running"})


@app.route("/test-db")
def test_db():
    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute("SELECT DB_NAME()")
    db_name = cursor.fetchone()[0]
    conn.close()
    return jsonify({"connected_database": db_name})


from flask import request

@app.route("/customer-last-purchase")
def customer_last_purchase():
    customer_id = request.args.get("customer_id", type=int)

    if not customer_id:
        return jsonify({"error": "customer_id is required"}), 400

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "{CALL dbo.usp_GetCustomerLastPurchase (?)}",
        customer_id
    )

    row = cursor.fetchone()
    conn.close()

    if row is None:
        return jsonify({
            "message": "No purchase found for this customer",
            "CustomerID": customer_id
        }), 404

    return jsonify({
        "CustomerID": customer_id,
        "SalesOrderID": row.SalesOrderID,
        "OrderDate": str(row.OrderDate),
        "TotalDue": float(row.TotalDue)
    })


@app.route("/update-product-price")
def update_product_price():
    product_id = request.args.get("product_id", type=int)
    new_price = request.args.get("new_price", type=float)

    if not product_id or not new_price:
        return jsonify({
            "error": "product_id and new_price are required"
        }), 400

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "{CALL dbo.usp_UpdateProductPrice (?, ?)}",
        product_id,
        new_price
    )

    conn.commit()
    conn.close()

    return jsonify({
        "message": "Product price updated successfully",
        "ProductID": product_id,
        "NewPrice": new_price
    })



@app.route("/supplier-purchase-summary")
def supplier_purchase_summary():
    vendor_id = request.args.get("vendor_id", type=int)

    if not vendor_id:
        return jsonify({"error": "vendor_id is required"}), 400

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "{CALL dbo.usp_GetSupplierPurchaseSummary (?)}",
        vendor_id
    )

    rows = cursor.fetchall()

    if not rows:
        conn.close()
        return jsonify({
            "message": "No purchase data found",
            "VendorID": vendor_id
        }), 404

    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


@app.route("/employee-performance")
def employee_performance():
    employee_id = request.args.get("employee_id", type=int)

    if not employee_id:
        return jsonify({"error": "employee_id is required"}), 400

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "{CALL dbo.usp_GetEmployeeSalesContribution (?)}",
        employee_id
    )

    row = cursor.fetchone()

    if row is None:
        conn.close()
        return jsonify({
            "message": "No data found for this employee",
            "EmployeeID": employee_id
        }), 404

    result = dict(zip([col[0] for col in cursor.description], row))
    conn.close()

    return jsonify(result)



# ============================
# REPORTS (NO PARAMETERS)
# ============================

@app.route("/reports/monthly-sales")
def report_monthly_sales():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("{CALL dbo.usp_GetMonthlySalesSummary}")
    rows = cursor.fetchall()

    if not rows:
        conn.close()
        return jsonify([])

    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


@app.route("/reports/top-customers")
def report_top_customers():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("{CALL dbo.usp_GetTopCustomers}")
    rows = cursor.fetchall()

    if not rows:
        conn.close()
        return jsonify([])

    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


@app.route("/reports/product-profitability")
def report_product_profitability():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("{CALL dbo.usp_ProductProfitabilityAnalysis}")
    rows = cursor.fetchall()

    if not rows:
        conn.close()
        return jsonify([])

    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


@app.route("/reports/salesperson-performance")
def report_salesperson_performance():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("{CALL dbo.usp_SalespersonPerformanceTrend}")
    rows = cursor.fetchall()

    if not rows:
        conn.close()
        return jsonify([])

    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


# ============================
# ANALYTICAL REPORTS (NO PARAMS)
# ============================

@app.route("/reports/mom_growth")
def report_mom_growth():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        WITH MonthlySales AS (
            SELECT
                FORMAT(OrderDate, 'yyyy-MM') AS SalesMonth,
                SUM(TotalDue) AS Revenue
            FROM Sales.SalesOrderHeader
            GROUP BY FORMAT(OrderDate, 'yyyy-MM')
        )
        SELECT
            SalesMonth,
            Revenue,
            LAG(Revenue) OVER (ORDER BY SalesMonth) AS PrevMonthRevenue,
            Revenue - LAG(Revenue) OVER (ORDER BY SalesMonth) AS MOM_Growth
        FROM MonthlySales
        ORDER BY SalesMonth
    """)

    rows = cursor.fetchall()
    columns = [col[0] for col in cursor.description]
    conn.close()
    return jsonify([dict(zip(columns, row)) for row in rows])


@app.route("/reports/yoy_growth")
def report_yoy_growth():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        WITH YearlySales AS (
            SELECT
                YEAR(OrderDate) AS SalesYear,
                SUM(TotalDue) AS Revenue
            FROM Sales.SalesOrderHeader
            GROUP BY YEAR(OrderDate)
        )
        SELECT
            SalesYear,
            Revenue,
            LAG(Revenue) OVER (ORDER BY SalesYear) AS LastYearRevenue,
            ROUND(
                (Revenue - LAG(Revenue) OVER (ORDER BY SalesYear)) * 100.0 /
                LAG(Revenue) OVER (ORDER BY SalesYear), 2
            ) AS YOY_Growth_Percent
        FROM YearlySales
        ORDER BY SalesYear
    """)

    rows = cursor.fetchall()
    columns = [col[0] for col in cursor.description]
    conn.close()
    return jsonify([dict(zip(columns, row)) for row in rows])

@app.route("/reports/top_products")
def report_top_products():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT *
        FROM (
            SELECT
                pc.Name AS Category,
                p.Name AS Product,
                SUM(sod.LineTotal) AS Revenue,
                RANK() OVER (
                    PARTITION BY pc.Name
                    ORDER BY SUM(sod.LineTotal) DESC
                ) AS ProductRank
            FROM Sales.SalesOrderDetail sod
            JOIN Production.Product p
                ON sod.ProductID = p.ProductID
            JOIN Production.ProductSubcategory ps
                ON p.ProductSubcategoryID = ps.ProductSubcategoryID
            JOIN Production.ProductCategory pc
                ON ps.ProductCategoryID = pc.ProductCategoryID
            GROUP BY pc.Name, p.Name
        ) t
        WHERE ProductRank <= 3
        ORDER BY Category, ProductRank
    """)

    rows = cursor.fetchall()
    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


@app.route("/reports/salesperson_rank")
def report_salesperson_rank():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT
            sp.BusinessEntityID AS SalesPersonID,
            SUM(soh.TotalDue) AS TotalSales,
            RANK() OVER (ORDER BY SUM(soh.TotalDue) DESC) AS SalesRank
        FROM Sales.SalesPerson sp
        JOIN Sales.SalesOrderHeader soh
            ON sp.BusinessEntityID = soh.SalesPersonID
        GROUP BY sp.BusinessEntityID
    """)

    rows = cursor.fetchall()
    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


@app.route("/reports/inventory_aging")
def report_inventory_aging():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT
            p.ProductID,
            p.Name,
            pi.Quantity,
            ROW_NUMBER() OVER (
                PARTITION BY p.ProductID
                ORDER BY pi.ModifiedDate
            ) AS StockSequence
        FROM Production.Product p
        JOIN Production.ProductInventory pi
            ON p.ProductID = pi.ProductID
    """)

    rows = cursor.fetchall()
    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


@app.route("/reports/purchase_frequency")
def report_purchase_frequency():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT
            CustomerID,
            OrderDate,
            LAG(OrderDate) OVER (
                PARTITION BY CustomerID
                ORDER BY OrderDate
            ) AS PreviousOrderDate,
            DATEDIFF(
                DAY,
                LAG(OrderDate) OVER (
                    PARTITION BY CustomerID
                    ORDER BY OrderDate
                ),
                OrderDate
            ) AS DaysBetweenOrders
        FROM Sales.SalesOrderHeader
    """)

    rows = cursor.fetchall()
    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


@app.route("/reports/running_total")
def report_running_total():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT
            OrderDate,
            TotalDue,
            SUM(TotalDue) OVER (
                ORDER BY OrderDate
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ) AS CumulativeRevenue
        FROM Sales.SalesOrderHeader
        ORDER BY OrderDate
    """)

    rows = cursor.fetchall()
    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])

@app.route("/reorder-inventory")
def reorder_inventory():
    product_id = request.args.get("product_id", type=int)
    quantity = request.args.get("quantity", type=int)

    if not product_id or not quantity:
        return jsonify({
            "error": "product_id and quantity are required"
        }), 400

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "{CALL dbo.usp_ReorderInventory (?, ?)}",
        product_id,
        quantity
    )

    conn.commit()
    conn.close()

    return jsonify({
        "message": "Inventory reordered successfully",
        "ProductID": product_id,
        "AddedQuantity": quantity
    })

@app.route("/cancel-sales-order")
def cancel_sales_order():
    sales_order_id = request.args.get("sales_order_id", type=int)

    if not sales_order_id:
        return jsonify({
            "error": "sales_order_id is required"
        }), 400

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "{CALL dbo.usp_CancelSalesOrder (?)}",
        sales_order_id
    )

    conn.commit()
    conn.close()

    return jsonify({
        "message": "Sales order cancelled successfully",
        "SalesOrderID": sales_order_id
    })


@app.route("/deactivate-product")
def deactivate_product():
    product_id = request.args.get("product_id", type=int)

    if not product_id:
        return jsonify({
            "error": "product_id is required"
        }), 400

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "{CALL dbo.usp_DeactivateProduct (?)}",
        product_id
    )

    conn.commit()
    conn.close()

    return jsonify({
        "message": "Product deactivated successfully",
        "ProductID": product_id
    })


@app.route("/inventory-reorder-plan")
def inventory_reorder_plan():
    reorder_level = request.args.get("reorder_level", type=int)
    reorder_qty = request.args.get("reorder_qty", type=int)

    if not reorder_level or not reorder_qty:
        return jsonify({
            "error": "reorder_level and reorder_qty are required"
        }), 400

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "{CALL dbo.usp_GenerateInventoryReorderPlan (?, ?)}",
        reorder_level,
        reorder_qty
    )

    rows = cursor.fetchall()

    if not rows:
        conn.close()
        return jsonify([])

    columns = [col[0] for col in cursor.description]
    conn.close()

    return jsonify([dict(zip(columns, row)) for row in rows])


if __name__ == "__main__":
    app.run(debug=True)
