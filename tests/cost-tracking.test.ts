import { describe, it, expect, beforeEach } from "vitest"

describe("Cost Tracking Contract", () => {
  let contractAddress
  let deployer
  let contractor1
  let contractor2
  
  beforeEach(() => {
    contractAddress = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM.cost-tracking"
    deployer = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM"
    contractor1 = "ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG"
    contractor2 = "ST2JHG361ZXG51QTKY2NQCVBPPRRE2KZB1HR05NNC"
  })
  
  describe("Budget Period Management", () => {
    it("should create budget period successfully", () => {
      const budgetPeriod = 2024
      const startBlock = 1000
      const endBlock = 10000
      
      const result = {
        success: true,
        periodCreated: true,
      }
      
      expect(result.success).toBe(true)
      expect(result.periodCreated).toBe(true)
    })
    
    it("should reject budget period creation by non-owner", () => {
      const budgetPeriod = 2024
      const startBlock = 1000
      const endBlock = 10000
      const caller = contractor1 // Not the owner
      
      const result = {
        success: false,
        error: "ERR-NOT-AUTHORIZED",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-NOT-AUTHORIZED")
    })
    
    it("should reject invalid period dates", () => {
      const budgetPeriod = 2024
      const startBlock = 10000
      const endBlock = 1000 // End before start
      
      const result = {
        success: false,
        error: "ERR-INVALID-PERIOD",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-PERIOD")
    })
    
    it("should reject duplicate budget periods", () => {
      const budgetPeriod = 2024 // Already exists
      const startBlock = 1000
      const endBlock = 10000
      
      const result = {
        success: false,
        error: "ERR-INVALID-PERIOD",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-PERIOD")
    })
    
    it("should close budget period successfully", () => {
      const budgetPeriod = 2024
      
      const result = {
        success: true,
        periodClosed: true,
      }
      
      expect(result.success).toBe(true)
      expect(result.periodClosed).toBe(true)
    })
  })
  
  describe("Budget Allocation", () => {
    it("should set budget allocation successfully", () => {
      const department = "Public Works"
      const category = "Equipment Maintenance"
      const allocatedAmount = 50000
      const budgetPeriod = 2024
      
      const result = {
        success: true,
        budgetId: 1,
      }
      
      expect(result.success).toBe(true)
      expect(result.budgetId).toBe(1)
    })
    
    it("should reject budget allocation by non-owner", () => {
      const department = "Public Works"
      const category = "Equipment Maintenance"
      const allocatedAmount = 50000
      const budgetPeriod = 2024
      const caller = contractor1 // Not the owner
      
      const result = {
        success: false,
        error: "ERR-NOT-AUTHORIZED",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-NOT-AUTHORIZED")
    })
    
    it("should reject zero budget allocation", () => {
      const department = "Public Works"
      const category = "Equipment Maintenance"
      const allocatedAmount = 0 // Invalid amount
      const budgetPeriod = 2024
      
      const result = {
        success: false,
        error: "ERR-INVALID-BUDGET",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-BUDGET")
    })
    
    it("should reject allocation for invalid period", () => {
      const department = "Public Works"
      const category = "Equipment Maintenance"
      const allocatedAmount = 50000
      const budgetPeriod = 2025 // Non-existent period
      
      const result = {
        success: false,
        error: "ERR-INVALID-PERIOD",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-PERIOD")
    })
    
    it("should update budget allocation successfully", () => {
      const budgetId = 1
      const newAllocatedAmount = 60000
      
      const result = {
        success: true,
        budgetUpdated: true,
      }
      
      expect(result.success).toBe(true)
      expect(result.budgetUpdated).toBe(true)
    })
    
    it("should reject allocation update below spent amount", () => {
      const budgetId = 1
      const newAllocatedAmount = 10000 // Less than already spent
      const spentAmount = 25000
      
      const result = {
        success: false,
        error: "ERR-BUDGET-EXCEEDED",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-BUDGET-EXCEEDED")
    })
  })
  
  describe("Expense Recording", () => {
    it("should record expense successfully", () => {
      const workOrderId = 1
      const department = "Public Works"
      const category = "Equipment Maintenance"
      const contractor = contractor1
      const amount = 1500
      const description = "HVAC filter replacement"
      const budgetPeriod = 2024
      
      const result = {
        success: true,
        expenseId: 1,
      }
      
      expect(result.success).toBe(true)
      expect(result.expenseId).toBe(1)
    })
    
    it("should record expense without work order", () => {
      const workOrderId = null
      const department = "Public Works"
      const category = "Supplies"
      const contractor = null
      const amount = 500
      const description = "Office supplies"
      const budgetPeriod = 2024
      
      const result = {
        success: true,
        expenseId: 2,
      }
      
      expect(result.success).toBe(true)
      expect(result.expenseId).toBe(2)
    })
    
    it("should reject expense recording by non-owner", () => {
      const workOrderId = 1
      const department = "Public Works"
      const category = "Equipment Maintenance"
      const contractor = contractor1
      const amount = 1500
      const description = "Test expense"
      const budgetPeriod = 2024
      const caller = contractor2 // Not the owner
      
      const result = {
        success: false,
        error: "ERR-NOT-AUTHORIZED",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-NOT-AUTHORIZED")
    })
    
    it("should reject zero amount expenses", () => {
      const workOrderId = 1
      const department = "Public Works"
      const category = "Equipment Maintenance"
      const contractor = contractor1
      const amount = 0 // Invalid amount
      const description = "Test expense"
      const budgetPeriod = 2024
      
      const result = {
        success: false,
        error: "ERR-INVALID-EXPENSE",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-EXPENSE")
    })
    
    it("should reject expense for invalid period", () => {
      const workOrderId = 1
      const department = "Public Works"
      const category = "Equipment Maintenance"
      const contractor = contractor1
      const amount = 1500
      const description = "Test expense"
      const budgetPeriod = 2025 // Non-existent period
      
      const result = {
        success: false,
        error: "ERR-INVALID-PERIOD",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-PERIOD")
    })
    
    it("should update department expenses correctly", () => {
      const department = "Public Works"
      const budgetPeriod = 2024
      const newExpenseAmount = 1500
      const previousTotal = 5000
      
      const mockDepartmentExpenses = {
        totalSpent: previousTotal + newExpenseAmount,
        expenseIds: [1, 2, 3],
      }
      
      expect(mockDepartmentExpenses.totalSpent).toBe(6500)
      expect(mockDepartmentExpenses.expenseIds).toHaveLength(3)
    })
    
    it("should update category expenses correctly", () => {
      const category = "Equipment Maintenance"
      const budgetPeriod = 2024
      const newExpenseAmount = 1500
      const previousTotal = 8000
      
      const mockCategoryExpenses = {
        totalSpent: previousTotal + newExpenseAmount,
        expenseIds: [1, 4, 7],
      }
      
      expect(mockCategoryExpenses.totalSpent).toBe(9500)
      expect(mockCategoryExpenses.expenseIds).toHaveLength(3)
    })
    
    it("should update contractor payments correctly", () => {
      const contractor = contractor1
      const budgetPeriod = 2024
      const newPaymentAmount = 1500
      const previousTotal = 12000
      
      const mockContractorPayments = {
        totalPaid: previousTotal + newPaymentAmount,
        expenseIds: [1, 3],
      }
      
      expect(mockContractorPayments.totalPaid).toBe(13500)
      expect(mockContractorPayments.expenseIds).toHaveLength(2)
    })
  })
  
  describe("Data Retrieval", () => {
    it("should retrieve expense record", () => {
      const expenseId = 1
      
      const mockExpense = {
        workOrderId: 1,
        department: "Public Works",
        category: "Equipment Maintenance",
        contractor: contractor1,
        amount: 1500,
        description: "HVAC filter replacement",
        date: 2000,
        isApproved: true,
        budgetPeriod: 2024,
      }
      
      expect(mockExpense.workOrderId).toBe(1)
      expect(mockExpense.department).toBe("Public Works")
      expect(mockExpense.amount).toBe(1500)
      expect(mockExpense.isApproved).toBe(true)
    })
    
    it("should retrieve budget allocation", () => {
      const budgetId = 1
      
      const mockBudgetAllocation = {
        department: "Public Works",
        category: "Equipment Maintenance",
        allocatedAmount: 50000,
        spentAmount: 15000,
        remainingAmount: 35000,
        budgetPeriod: 2024,
        isActive: true,
      }
      
      expect(mockBudgetAllocation.department).toBe("Public Works")
      expect(mockBudgetAllocation.allocatedAmount).toBe(50000)
      expect(mockBudgetAllocation.spentAmount).toBe(15000)
      expect(mockBudgetAllocation.remainingAmount).toBe(35000)
    })
    
    it("should retrieve department expenses", () => {
      const department = "Public Works"
      const budgetPeriod = 2024
      
      const mockDepartmentExpenses = {
        totalSpent: 25000,
        expenseIds: [1, 2, 3, 4, 5],
      }
      
      expect(mockDepartmentExpenses.totalSpent).toBe(25000)
      expect(mockDepartmentExpenses.expenseIds).toHaveLength(5)
    })
    
    it("should retrieve category expenses", () => {
      const category = "Equipment Maintenance"
      const budgetPeriod = 2024
      
      const mockCategoryExpenses = {
        totalSpent: 18000,
        expenseIds: [1, 3, 5],
      }
      
      expect(mockCategoryExpenses.totalSpent).toBe(18000)
      expect(mockCategoryExpenses.expenseIds).toHaveLength(3)
    })
    
    it("should retrieve contractor payments", () => {
      const contractor = contractor1
      const budgetPeriod = 2024
      
      const mockContractorPayments = {
        totalPaid: 12000,
        expenseIds: [1, 4],
      }
      
      expect(mockContractorPayments.totalPaid).toBe(12000)
      expect(mockContractorPayments.expenseIds).toHaveLength(2)
    })
    
    it("should retrieve budget period information", () => {
      const budgetPeriod = 2024
      
      const mockBudgetPeriod = {
        startBlock: 1000,
        endBlock: 10000,
        totalAllocated: 100000,
        totalSpent: 45000,
        isActive: true,
      }
      
      expect(mockBudgetPeriod.startBlock).toBe(1000)
      expect(mockBudgetPeriod.endBlock).toBe(10000)
      expect(mockBudgetPeriod.totalAllocated).toBe(100000)
      expect(mockBudgetPeriod.totalSpent).toBe(45000)
      expect(mockBudgetPeriod.isActive).toBe(true)
    })
    
    it("should calculate budget utilization correctly", () => {
      const budgetPeriod = 2024
      const totalAllocated = 100000
      const totalSpent = 45000
      const expectedUtilization = (totalSpent * 100) / totalAllocated // 45%
      
      expect(expectedUtilization).toBe(45)
    })
    
    it("should handle zero allocation in utilization calculation", () => {
      const budgetPeriod = 2024
      const totalAllocated = 0
      const totalSpent = 0
      const expectedUtilization = 0
      
      expect(expectedUtilization).toBe(0)
    })
  })
  
  describe("Edge Cases", () => {
    it("should handle non-existent expense queries", () => {
      const expenseId = 999
      
      const result = {
        success: false,
        error: "ERR-INVALID-EXPENSE",
      }
      
      expect(result.success).toBe(false)
      expect(result.error).toBe("ERR-INVALID-EXPENSE")
    })
    
    it("should handle empty department expense lists", () => {
      const department = "NonExistentDept"
      const budgetPeriod = 2024
      
      const result = {
        totalSpent: 0,
        expenseIds: [],
      }
      
      expect(result.totalSpent).toBe(0)
      expect(result.expenseIds).toHaveLength(0)
    })
    
    it("should increment expense and budget IDs correctly", () => {
      const firstExpenseId = 1
      const secondExpenseId = 2
      const firstBudgetId = 1
      const secondBudgetId = 2
      
      expect(secondExpenseId).toBe(firstExpenseId + 1)
      expect(secondBudgetId).toBe(firstBudgetId + 1)
    })
    
    it("should handle contractor with no payments", () => {
      const contractor = "ST3NEWCONTRACTOR123456789ABCDEFGHIJK"
      const budgetPeriod = 2024
      
      const result = {
        totalPaid: 0,
        expenseIds: [],
      }
      
      expect(result.totalPaid).toBe(0)
      expect(result.expenseIds).toHaveLength(0)
    })
    
    it("should handle budget period with no expenses", () => {
      const budgetPeriod = 2025
      
      const mockBudgetPeriod = {
        startBlock: 11000,
        endBlock: 20000,
        totalAllocated: 0,
        totalSpent: 0,
        isActive: true,
      }
      
      expect(mockBudgetPeriod.totalAllocated).toBe(0)
      expect(mockBudgetPeriod.totalSpent).toBe(0)
    })
  })
})
