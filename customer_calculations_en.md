# Customer Financial & Mathematical Operations Guide (English Version)

This document contains a comprehensive breakdown of all mathematical formulas, financial ledgers, and database calculations executed by **Tajer POS** when managing customers, debts, invoices, and payments.

---

## 📑 Customer Calculation Ledger Operations

### 1️⃣ New Credit Sale Calculation (On Debt)
When making a sales invoice for a specific customer, the updated debt balance is calculated as follows:

$$\text{New Debt Balance} = \text{Previous Debt} + (\text{Invoice Total} - \text{Discount}) - \text{Immediate Payment}$$

* **Database Updates:**
  * **Customer Table (`customers`):** Updates `deptAmount` field for the customer.
  * **Cash Drawer (`existingAmount`):** Immediate upfront payments are added directly to the cash drawer balance:
    $$\text{existingAmount} = \text{existingAmount} + \text{Immediate Payment}$$

---

### 2️⃣ Debt Payment Calculation (payDept)
When a customer pays a partial or full amount towards their outstanding debt:

1. **Update Customer Balance:**
   $$\text{New Customer Debt} = \text{Current Debt} - \text{Payment Amount}$$

2. **Update Cash Drawer Liquidity:**
   $$\text{existingAmount} = \text{existingAmount} + \text{Payment Amount}$$

3. **Update Daily Sales & Rewards Ledger (`reward`):**
   $$\text{Today Total Sales} = \text{Current Sales} + \text{Payment Amount}$$

4. **Invoice Status Reconciliation (`status`):**
   * Iterates through pending unpaid invoices chronologically (from oldest to newest). Once an invoice amount is covered, its status changes from `not paid` to `paid`, and its profit is recorded in today's earned profit ledger.

---

### 3️⃣ Delete Customer Payment Calculation (deletePayCustomer)
When reverting or deleting a previously recorded customer payment:

1. **Restore Debt to Customer Account:**
   $$\text{New Customer Debt} = \text{Current Debt} + \text{Deleted Payment Amount}$$

2. **Revert Sales & Profit Ledger:**
   $$\text{Today Total Sales} = \text{Recorded Sales} - \text{Deleted Payment Amount}$$

3. **Reopen Reconciled Invoices:**
   * Affected invoices covered by the deleted payment revert their status from `paid` to `not paid`, and their profit is deducted from the daily reward ledger.

---

### 4️⃣ Delete Customer Sales Invoice (deleteInvoice)
When deleting a customer's sales invoice:

$$\text{New Customer Debt} = \text{Current Debt} - \text{Deleted Invoice Total}$$

* The invoice amount is deducted from the daily sales ledger.

---

### 5️⃣ Customer Sales Return Calculation (addReturnInvoice)
When a customer returns items:

$$\text{New Customer Debt} = \text{Current Debt} - \text{Returned Items Total}$$

---

### 6️⃣ Full Customer Account Reset (resetAccount)
When fully clearing and closing a customer's account:

1. **Full Payoff:** Remaining debt balance is settled `deptAmount = 0.0`.
2. **Daily Ledger Update:** Final payoff amount is added to sales and cash drawer.
3. **Database Ledger Cleaning:** Deletes all payment entries from `customerPaying`, all invoice headers from `salesInvoicesNew`, and all line items from `salesNew` associated with this customer, resetting the account to zero history.

---

### 7️⃣ Global Currency Financial Scaling for Customer Debts (updateReward)
When changing the active currency rate by a multiplier $\text{percentage}$:

$$\text{New Customer Debt} = \text{percentage} \times \text{Old Customer Debt}$$

$$\text{New Payment Entry} = \text{percentage} \times \text{Old Payment Entry}$$

---

### 8️⃣ Minimum Price Currency Rounding (roundToUsablePrice)
All customer debt payments and invoice totals are rounded to usable cash denomination increments (e.g. multiples of 500 L.S):

$$\text{Rounded Price} = \left(\text{Round}\left(\frac{\text{Price}}{\text{minimumPrice}}\right)\right) \times \text{minimumPrice}$$

This prevents fractional small change amounts that cannot be handled physically during cash payment transactions.
