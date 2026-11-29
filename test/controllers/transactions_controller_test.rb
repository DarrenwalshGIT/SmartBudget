require "test_helper"

# Tests the pages used to manage SmartBudget transactions.
class TransactionsControllerTest < ActionDispatch::IntegrationTest
  # The transactions page should load and display its heading.
  test "should display transactions index" do
    get transactions_path

    assert_response :success
    assert_select "h1", text: "Transactions"
  end

  # Existing transactions should appear on the page.
  test "should display saved transactions" do
    get transactions_path

    assert_response :success
    assert_select "body", text: /Weekly groceries/
    assert_select "body", text: /Monthly salary/
  end


  # Checks that a valid transaction is saved successfully.
  test "should create a transaction" do
    # Record the starting number of transactions.
    assert_difference("Transaction.count", 1) do
      post transactions_path, params: {
        transaction: {
          description: "Electricity bill",
          amount: "120.50",
          transaction_type: "expense",
          transaction_date: Date.current,
          category_id: categories(:one).id
        }
      }
    end

    # Return to the Transactions page after saving.
    assert_redirected_to transactions_path

    # Confirm the new record contains the expected details.
    transaction = Transaction.order(:id).last
    assert_equal "Electricity bill", transaction.description
    assert_equal BigDecimal("120.50"), transaction.amount
    assert_equal "expense", transaction.transaction_type
  end

  # Checks that a transaction is removed successfully.
  test "should delete a transaction" do
    transaction = transactions(:one)

    # Confirm that deleting reduces the number of records by one.
    assert_difference("Transaction.count", -1) do
      delete transaction_path(transaction)
    end

    # Return to the Transactions page after deletion.
    assert_redirected_to transactions_path

    # Confirm the deleted transaction no longer exists.
    assert_not Transaction.exists?(transaction.id)
  end

  # Checks that an existing transaction can be updated.
  test "should update a transaction" do
    transaction = transactions(:one)

    patch transaction_path(transaction), params: {
      transaction: {
        description: "Updated weekly groceries",
        amount: "85.50"
      }
    }

    # Confirm the user returns to the Transactions page.
    assert_redirected_to transactions_path

    # Reload the transaction to check the saved database values.
    transaction.reload
    assert_equal "Updated weekly groceries", transaction.description
    assert_equal BigDecimal("85.50"), transaction.amount
  end

  # Checks that invalid changes are rejected.
  test "should not update a transaction with invalid data" do
    transaction = transactions(:one)
    original_description = transaction.description

    # A blank description should fail validation.
    patch transaction_path(transaction), params: {
      transaction: {
        description: ""
      }
    }

    # The edit form should display validation errors.
    assert_response :unprocessable_entity
    assert_select ".alert-danger"

    # Confirm the original database value has not changed.
    transaction.reload
    assert_equal original_description, transaction.description
  end
end
