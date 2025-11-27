using demo;
using System;
using System.Data.Entity;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Controls;

namespace demo
{
    public partial class EditOrderWindow : Window
    {
        private ShoeStoreDBEntities _context;
        private Orders _currentOrder;
        private bool _isNewOrder = false;
        private string user_role, user_name;
        private int? _selectedProductID;
        private int _productCount = 1;

        public EditOrderWindow(Orders selectedOrder, string user_role, string user_name)
        {
            InitializeComponent();
            _context = new ShoeStoreDBEntities();
            this.user_role = user_role;
            this.user_name = user_name;

            if (selectedOrder == null)
            {
                _currentOrder = new Orders(); // Создаем новый объект заказа
                _isNewOrder = true;
                this.Title = "Добавление заказа - ООО «Обувь»";
                WindowTitle.Text = "Добавление нового заказа";
            }
            else
            {
                _isNewOrder = false;
                _currentOrder = _context.Orders
                    .Include(o => o.OrderItems)
                    .Include(o => o.OrderStatuses)
                    .FirstOrDefault(o => o.OrderID == selectedOrder.OrderID);
                
                if (_currentOrder == null)
                {
                    MessageBox.Show("Заказ не найден в базе данных", "Ошибка", 
                        MessageBoxButton.OK, MessageBoxImage.Error);
                    this.Close();
                    return;
                }

                this.Title = "Редактирование заказа - ООО «Обувь»";
                WindowTitle.Text = "Редактирование заказа";
            }

            LoadComboBoxData();
            LoadOrderData();
        }

        private void LoadComboBoxData()
        {
            try
            {
                // Загружаем клиентов
                var clients = _context.Users.Where(u => u.IsActive).ToList();
                // Добавляем свойство FullName через анонимный тип
                ClientComboBox.ItemsSource = clients.Select(u => new { 
                    UserID = u.UserID, 
                    FullName = $"{u.FirstName ?? ""} {u.LastName ?? ""} {u.MiddleName ?? ""}".Trim() 
                }).ToList();
                ClientComboBox.DisplayMemberPath = "FullName";
                ClientComboBox.SelectedValuePath = "UserID";

                // Загружаем статусы из таблицы OrderStatuses
                var statuses = _context.OrderStatuses.ToList();
                StatusComboBox.ItemsSource = statuses;
                StatusComboBox.DisplayMemberPath = "StatusName";
                StatusComboBox.SelectedValuePath = "StatusID";
                
                // Устанавливаем статус "Новый" по умолчанию
                var newStatus = statuses.FirstOrDefault(s => s.StatusName == "Новый");
                if (newStatus != null)
                {
                    StatusComboBox.SelectedValue = newStatus.StatusID;
                }
                else if (statuses.Count > 0)
                {
                    // Если статус "Новый" не найден, выбираем первый
                    StatusComboBox.SelectedIndex = 0;
                }

                // Загружаем товары с категориями для правильного отображения
                var products = _context.Products
                    .Include(p => p.Categories)
                    .Where(p => p.IsActive)
                    .ToList();
                
                // Создаем список с отформатированным отображением
                ProductComboBox.ItemsSource = products.Select(p => new {
                    ProductID = p.ProductID,
                    DisplayText = $"{p.Name} ({p.Categories?.CategoryName ?? "Без категории"})",
                    Product = p
                }).ToList();
                ProductComboBox.DisplayMemberPath = "DisplayText";
                ProductComboBox.SelectedValuePath = "ProductID";
                ProductComboBox.SelectionChanged += ProductComboBox_SelectionChanged;

                // Загружаем адреса пунктов выдачи из таблицы Warehouses
                var warehouses = _context.Warehouses.ToList();
                AddressComboBox.ItemsSource = warehouses;
                AddressComboBox.DisplayMemberPath = "WarehouseName";
                AddressComboBox.SelectedValuePath = "WarehouseID";
            }
            catch (System.Data.SqlClient.SqlException sqlEx)
            {
                MessageBox.Show($"Ошибка подключения к базе данных: {sqlEx.Message}\nПроверьте подключение к SQL Server.",
                    "Ошибка подключения", MessageBoxButton.OK, MessageBoxImage.Error);
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка загрузки данных: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void ProductComboBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            if (ProductComboBox.ItemsSource == null) return;

            // Получаем выбранный ProductID
            if (ProductComboBox.SelectedValue is int productID)
            {
                _selectedProductID = productID;
                
                // Находим товар в списке
                var selectedItem = ProductComboBox.SelectedItem;
                Products selectedProduct = null;
                
                // Получаем товар из анонимного объекта
                var productProperty = selectedItem?.GetType().GetProperty("Product");
                if (productProperty != null)
                {
                    selectedProduct = productProperty.GetValue(selectedItem) as Products;
                }
                
                // Если не получилось, загружаем из контекста
                if (selectedProduct == null)
                {
                    selectedProduct = _context.Products
                        .Include(p => p.Stock)
                        .Include(p => p.Discounts)
                        .FirstOrDefault(p => p.ProductID == productID);
                }
                
                if (selectedProduct != null)
                {
                    // Показываем информацию о товаре
                ProductInfoBorder.Visibility = Visibility.Visible;
                ProductInfoText.Text = $"ID: {selectedProduct.SKU ?? "N/A"} - {selectedProduct.Name ?? "Без названия"}";
                ProductPriceText.Text = $"Цена: {selectedProduct.BasePrice:N0} руб";
                int totalStock = selectedProduct.Stock?.Sum(s => s.Quantity) ?? 0;
                ProductStockText.Text = $"На складе: {totalStock} шт";

                var activeDiscount = selectedProduct.Discounts?.FirstOrDefault(d => d.IsActive);
                if (activeDiscount != null && activeDiscount.DiscountPercent > 0)
                {
                    decimal discountedPrice = selectedProduct.BasePrice * (1 - activeDiscount.DiscountPercent / 100.0m);
                    ProductPriceText.Text += $" (со скидкой {activeDiscount.DiscountPercent}%: {discountedPrice:N0} руб)";
                }

                    // Сбрасываем количество к 1 при смене товара
                    ProductCountTextBox.Text = "1";
                    _productCount = 1;
                }
            }
            else
            {
                _selectedProductID = null;
                ProductInfoBorder.Visibility = Visibility.Collapsed;
            }
        }

        private void LoadOrderData()
        {
            if (!_isNewOrder && _currentOrder != null)
            {
                ClientComboBox.SelectedValue = _currentOrder.UserID;
                OrderDatePicker.SelectedDate = _currentOrder.OrderDate;
                
                // Используем CreatedAt как дату доставки (или можно добавить отдельное поле)
                DateOfIssuePicker.SelectedDate = _currentOrder.CreatedAt;
                
                // Ищем склад по адресу из Comment
                if (!string.IsNullOrEmpty(_currentOrder.Comment))
                {
                    var warehouse = _context.Warehouses
                        .FirstOrDefault(w => w.WarehouseName == _currentOrder.Comment || w.Address == _currentOrder.Comment);
                    if (warehouse != null)
                    {
                        AddressComboBox.SelectedValue = warehouse.WarehouseID;
                    }
                }
                
                StatusComboBox.SelectedValue = _currentOrder.StatusID;

                // Загружаем товар для существующего заказа
                var orderItem = _currentOrder.OrderItems?.FirstOrDefault();

                if (orderItem != null && orderItem.ProductID > 0)
                {
                    // Находим товар в списке ComboBox по ProductID
                    var itemsList = ProductComboBox.ItemsSource.Cast<dynamic>().ToList();
                    var productToSelect = itemsList.FirstOrDefault(item => item.ProductID == orderItem.ProductID);
                    
                    if (productToSelect != null)
                    {
                        ProductComboBox.SelectionChanged -= ProductComboBox_SelectionChanged;
                        ProductComboBox.SelectedValue = orderItem.ProductID;
                        _selectedProductID = orderItem.ProductID;
                        ProductComboBox.SelectionChanged += ProductComboBox_SelectionChanged;
                        
                        // Загружаем количество товара
                        ProductCountTextBox.Text = orderItem.Quantity.ToString();
                        _productCount = orderItem.Quantity;
                        
                        // Получаем объект Products для обновления информации
                        var product = productToSelect.Product as Products;
                        if (product == null)
                        {
                            product = _context.Products
                                .Include(p => p.Stock)
                                .Include(p => p.Discounts)
                                .FirstOrDefault(p => p.ProductID == orderItem.ProductID);
                        }
                        
                        if (product != null)
                        {
                            UpdateProductInfo(product);
                        }
                    }
                }
            }
            else
            {
                // Значения по умолчанию для нового заказа
                OrderDatePicker.SelectedDate = DateTime.Now;
                DateOfIssuePicker.SelectedDate = DateTime.Now.AddDays(7);
                ProductCountTextBox.Text = "1";
                _productCount = 1;

                // Статус "Новый" уже установлен в LoadComboBoxData, но убедимся
                if (StatusComboBox.SelectedValue == null)
                {
                    var newStatus = _context.OrderStatuses.FirstOrDefault(s => s.StatusName == "Новый");
                    if (newStatus != null)
                    {
                        StatusComboBox.SelectedValue = newStatus.StatusID;
                    }
                    else if (StatusComboBox.Items.Count > 0)
                    {
                        StatusComboBox.SelectedIndex = 0;
                    }
                }
            }
        }

        private void UpdateProductInfo(Products product)
        {
            ProductInfoBorder.Visibility = Visibility.Visible;
            ProductInfoText.Text = $"ID: {product.SKU ?? "N/A"} - {product.Name ?? "Без названия"}";
            ProductPriceText.Text = $"Цена: {product.BasePrice:N0} руб";
            int totalStock = product.Stock?.Sum(s => s.Quantity) ?? 0;
            ProductStockText.Text = $"На складе: {totalStock} шт";

            var activeDiscount = product.Discounts?.FirstOrDefault(d => d.IsActive);
            if (activeDiscount != null && activeDiscount.DiscountPercent > 0)
            {
                decimal discountedPrice = product.BasePrice * (1 - activeDiscount.DiscountPercent / 100.0m);
                ProductPriceText.Text += $" (со скидкой {activeDiscount.DiscountPercent}%: {discountedPrice:N0} руб)";
            }
        }

        private void SaveBtn_Click(object sender, RoutedEventArgs e)
        {
            // Защита от множественного нажатия
            SaveBtn.IsEnabled = false;
            ExitBtn.IsEnabled = false;

            try
            {
                // Валидация данных
                StringBuilder error = ValidateInput();
                if (error.Length > 0)
                {
                    MessageBox.Show(error.ToString(), "Ошибка валидации", 
                        MessageBoxButton.OK, MessageBoxImage.Error);
                    SaveBtn.IsEnabled = true;
                    ExitBtn.IsEnabled = true;
                    return;
                }

                // Используем новый контекст для сохранения
                using (var saveContext = new ShoeStoreDBEntities())
                {
                    if (_isNewOrder)
                    {
                        CreateNewOrder(saveContext);
                    }
                    else
                    {
                        UpdateExistingOrder(saveContext);
                    }
                }

                this.DialogResult = true;
                this.Close();
            }
            catch (System.Data.Entity.Infrastructure.DbUpdateException dbEx)
            {
                HandleDbUpdateException(dbEx);
            }
            catch (System.Data.SqlClient.SqlException sqlEx)
            {
                HandleSqlException(sqlEx);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при сохранении: {ex.Message}", "Ошибка", 
                    MessageBoxButton.OK, MessageBoxImage.Error);
                System.Diagnostics.Debug.WriteLine($"Exception: {ex}");
            }
            finally
            {
                SaveBtn.IsEnabled = true;
                ExitBtn.IsEnabled = true;
            }
        }

        private StringBuilder ValidateInput()
        {
            StringBuilder error = new StringBuilder();

            if (ClientComboBox.SelectedValue == null)
                error.AppendLine("Выберите клиента");

            if (OrderDatePicker.SelectedDate == null)
                error.AppendLine("Укажите дату заказа");

            if (DateOfIssuePicker.SelectedDate == null)
                error.AppendLine("Укажите дату получения");

            if (AddressComboBox.SelectedValue == null)
                error.AppendLine("Выберите адрес доставки");

            if (StatusComboBox.SelectedValue == null)
                error.AppendLine("Выберите статус");

            // Проверяем выбранный товар
            if (ProductComboBox.SelectedValue is int productID)
            {
                if (!_selectedProductID.HasValue)
                {
                    _selectedProductID = productID;
                }
                
                // Загружаем товар для проверки количества
                var selectedProduct = _context.Products
                    .Include(p => p.Stock)
                    .FirstOrDefault(p => p.ProductID == productID);
                
                if (selectedProduct != null)
                {
                    // Проверяем количество товара
                    if (!int.TryParse(ProductCountTextBox.Text, out int count) || count <= 0)
                    {
                        error.AppendLine("Введите корректное количество товара (целое число больше 0)");
                    }
                    else
                    {
                        int totalStock = selectedProduct.Stock?.Sum(s => s.Quantity) ?? 0;
                        if (count > totalStock)
                        {
                            error.AppendLine($"Недостаточно товара на складе. Доступно: {totalStock} шт.");
                        }
                        else
                        {
                            _productCount = count;
                        }
                    }
                }
            }
            else
            {
                if (ProductComboBox.SelectedValue == null || !_selectedProductID.HasValue)
                    error.AppendLine("Выберите товар");
            }

            // Валидация дат
            if (OrderDatePicker.SelectedDate.HasValue && DateOfIssuePicker.SelectedDate.HasValue)
            {
                if (OrderDatePicker.SelectedDate.Value > DateOfIssuePicker.SelectedDate.Value)
                {
                    error.AppendLine("Дата получения не может быть раньше даты заказа");
                }
                
                if (_isNewOrder)
                {
                    DateTime today = DateTime.Today;
                    if (OrderDatePicker.SelectedDate.Value.Date < today)
                        error.AppendLine("Дата заказа не может быть в прошлом");
                    if (OrderDatePicker.SelectedDate.Value.Date > today)
                        error.AppendLine("Дата заказа не может быть в будущем");
                }
            }

            return error;
        }

        private void CreateNewOrder(ShoeStoreDBEntities saveContext)
        {
            try
            {
                // Получаем выбранный товар для расчета цены
                var selectedProduct = saveContext.Products
                    .Include(p => p.Discounts)
                    .FirstOrDefault(p => p.ProductID == _selectedProductID);
                
                if (selectedProduct == null)
                {
                    MessageBox.Show("Товар не найден", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
                    return;
                }

                // Рассчитываем цену с учетом скидки
                decimal unitPrice = selectedProduct.BasePrice;
                decimal discountPercent = 0;
                var activeDiscount = selectedProduct.Discounts?.FirstOrDefault(d => d.IsActive);
                if (activeDiscount != null)
                {
                    discountPercent = activeDiscount.DiscountPercent;
                    unitPrice = selectedProduct.BasePrice * (1 - discountPercent / 100.0m);
                }
                
                decimal totalAmount = unitPrice * _productCount;

                // Создаем новый заказ
                var newOrder = new Orders
                {
                    OrderNumber = $"ORD-{DateTime.Now:yyyyMMddHHmmss}",
                    UserID = (int)ClientComboBox.SelectedValue,
                    OrderDate = OrderDatePicker.SelectedDate.Value,
                    StatusID = (int?)StatusComboBox.SelectedValue,
                    Comment = GetSelectedWarehouseAddress(),
                    TotalAmount = totalAmount,
                    CreatedAt = DateOfIssuePicker.SelectedDate ?? DateTime.Now
                };

                saveContext.Orders.Add(newOrder);
                saveContext.SaveChanges();
                
                // Получаем сгенерированный ID
                int newOrderId = newOrder.OrderID;

                // Добавляем товар в заказ с указанием количества
                var orderItem = new OrderItems
                {
                    OrderID = newOrderId,
                    ProductID = _selectedProductID.Value,
                    Quantity = _productCount,
                    UnitPrice = selectedProduct.BasePrice,
                    DiscountPercent = discountPercent
                };

                saveContext.OrderItems.Add(orderItem);
                saveContext.SaveChanges();

                MessageBox.Show($"Заказ успешно добавлен. Номер заказа: {newOrder.OrderNumber}\nКоличество товара: {_productCount} шт.", "Успех", 
                    MessageBoxButton.OK, MessageBoxImage.Information);
            }
            catch (System.Data.SqlClient.SqlException sqlEx)
            {
                // Если все еще возникает ошибка с ID, используем альтернативный метод
                if (sqlEx.Number == 544 || sqlEx.Message.Contains("IDENTITY"))
                {
                    CreateNewOrderWithManualId(saveContext);
                }
                else
                {
                    throw;
                }
            }
        }

        // Альтернативный метод на случай проблем с Identity
        private void CreateNewOrderWithManualId(ShoeStoreDBEntities saveContext)
        {
            // Получаем выбранный товар
            var selectedProduct = saveContext.Products
                .Include(p => p.Discounts)
                .FirstOrDefault(p => p.ProductID == _selectedProductID);
            
            if (selectedProduct == null)
            {
                MessageBox.Show("Товар не найден", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
                return;
            }

            // Рассчитываем цену
            decimal unitPrice = selectedProduct.BasePrice;
            decimal discountPercent = 0;
            var activeDiscount = selectedProduct.Discounts?.FirstOrDefault(d => d.IsActive);
            if (activeDiscount != null)
            {
                discountPercent = activeDiscount.DiscountPercent;
                unitPrice = selectedProduct.BasePrice * (1 - discountPercent / 100.0m);
            }
            
            decimal totalAmount = unitPrice * _productCount;

            // Получаем максимальный существующий ID
            var maxOrderId = saveContext.Orders.Any() 
                ? saveContext.Orders.Max(o => o.OrderID) 
                : 0;

                var newOrder = new Orders
                {
                    OrderID = maxOrderId + 1, // Генерируем ID вручную
                    OrderNumber = $"ORD-{DateTime.Now:yyyyMMddHHmmss}",
                    UserID = (int)ClientComboBox.SelectedValue,
                    OrderDate = OrderDatePicker.SelectedDate.Value,
                    StatusID = (int?)StatusComboBox.SelectedValue,
                    Comment = GetSelectedWarehouseAddress(),
                    TotalAmount = totalAmount,
                    CreatedAt = DateOfIssuePicker.SelectedDate ?? DateTime.Now
                };

            saveContext.Orders.Add(newOrder);
            saveContext.SaveChanges();
            
            int newOrderId = newOrder.OrderID;

            var orderItem = new OrderItems
            {
                OrderID = newOrderId,
                ProductID = _selectedProductID.Value,
                Quantity = _productCount,
                UnitPrice = selectedProduct.BasePrice,
                DiscountPercent = discountPercent
            };

            saveContext.OrderItems.Add(orderItem);
            saveContext.SaveChanges();

            MessageBox.Show($"Заказ успешно добавлен. Номер заказа: {newOrder.OrderNumber}\nКоличество товара: {_productCount} шт.", "Успех", 
                MessageBoxButton.OK, MessageBoxImage.Information);
        }

        private void UpdateExistingOrder(ShoeStoreDBEntities saveContext)
        {
            // Редактируем существующий заказ
            var orderToUpdate = saveContext.Orders
                .Include(o => o.OrderItems)
                .FirstOrDefault(o => o.OrderID == _currentOrder.OrderID);

            if (orderToUpdate == null)
            {
                MessageBox.Show("Заказ не найден в базе данных", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
                return;
            }

            // Получаем выбранный товар для расчета цены
            var selectedProduct = saveContext.Products
                .Include(p => p.Discounts)
                .FirstOrDefault(p => p.ProductID == _selectedProductID);
            
            if (selectedProduct == null)
            {
                MessageBox.Show("Товар не найден", "Ошибка", MessageBoxButton.OK, MessageBoxImage.Error);
                return;
            }

            // Рассчитываем цену
            decimal unitPrice = selectedProduct.BasePrice;
            decimal discountPercent = 0;
            var activeDiscount = selectedProduct.Discounts?.FirstOrDefault(d => d.IsActive);
            if (activeDiscount != null)
            {
                discountPercent = activeDiscount.DiscountPercent;
                unitPrice = selectedProduct.BasePrice * (1 - discountPercent / 100.0m);
            }
            
            decimal totalAmount = unitPrice * _productCount;

            // Обновляем данные заказа
            orderToUpdate.UserID = (int)ClientComboBox.SelectedValue;
            orderToUpdate.OrderDate = OrderDatePicker.SelectedDate.Value;
            orderToUpdate.StatusID = (int?)StatusComboBox.SelectedValue;
            orderToUpdate.Comment = GetSelectedWarehouseAddress();
            orderToUpdate.TotalAmount = totalAmount;
            orderToUpdate.CreatedAt = DateOfIssuePicker.SelectedDate ?? DateTime.Now;

            // Обновляем товар в заказе
            var existingOrderItem = orderToUpdate.OrderItems?.FirstOrDefault();
            if (existingOrderItem != null)
            {
                // Обновляем существующий товар
                existingOrderItem.ProductID = _selectedProductID.Value;
                existingOrderItem.Quantity = _productCount;
                existingOrderItem.UnitPrice = selectedProduct.BasePrice;
                existingOrderItem.DiscountPercent = discountPercent;
            }
            else
            {
                // Добавляем новый товар
                var orderItem = new OrderItems
                {
                    OrderID = orderToUpdate.OrderID,
                    ProductID = _selectedProductID.Value,
                    Quantity = _productCount,
                    UnitPrice = selectedProduct.BasePrice,
                    DiscountPercent = discountPercent
                };
                saveContext.OrderItems.Add(orderItem);
            }

            saveContext.SaveChanges();

            MessageBox.Show($"Заказ успешно обновлен. Количество товара: {_productCount} шт.", "Успех",
                MessageBoxButton.OK, MessageBoxImage.Information);
        }

        private void HandleDbUpdateException(System.Data.Entity.Infrastructure.DbUpdateException dbEx)
        {
            string errorMessage = "Ошибка при сохранении данных.\n";
            
            var sqlException = dbEx.GetBaseException() as System.Data.SqlClient.SqlException;
            if (sqlException != null)
            {
                errorMessage += GetSqlExceptionDetails(sqlException);
            }
            else
            {
                errorMessage += dbEx.Message;
            }

            MessageBox.Show(errorMessage, "Ошибка базы данных", 
                MessageBoxButton.OK, MessageBoxImage.Error);
        }

        private void HandleSqlException(System.Data.SqlClient.SqlException sqlEx)
        {
            string errorMessage = "Ошибка базы данных.\n";
            errorMessage += GetSqlExceptionDetails(sqlEx);
            
            MessageBox.Show(errorMessage, "Ошибка базы данных", 
                MessageBoxButton.OK, MessageBoxImage.Error);
        }

        private string GetSqlExceptionDetails(System.Data.SqlClient.SqlException sqlEx)
        {
            System.Diagnostics.Debug.WriteLine($"SQL Exception Number: {sqlEx.Number}, Message: {sqlEx.Message}");

            switch (sqlEx.Number)
            {
                case 544: // Cannot insert explicit value for identity column
                    return "Ошибка 544: Проблема с автоинкрементом ID.\n" +
                           "Проверьте настройки базы данных - поле order_id должно быть IDENTITY.";

                case 2627: // Нарушение первичного ключа
                    return "Нарушение уникальности: Запись с таким идентификатором уже существует.";

                case 547: // Нарушение внешнего ключа
                    return "Нарушение связей между данными.\n\n" +
                           "Проверьте:\n" +
                           "• Что выбранный клиент существует\n" +
                           "• Что выбранный статус существует\n" +
                           "• Что выбранный товар существует";

                case 515: // NULL значение для обязательного поля
                    return "Обязательные поля не заполнены.";

                case -2: // Timeout
                    return "Превышено время ожидания операции с базой данных.";

                default:
                    return $"Ошибка SQL Server (Код: {sqlEx.Number}): {sqlEx.Message}";
            }
        }

        private void ExitBtn_Click(object sender, RoutedEventArgs e)
        {
            var result = MessageBox.Show(
                "Все несохраненные изменения будут потеряны. Продолжить?",
                "Подтверждение",
                MessageBoxButton.YesNo,
                MessageBoxImage.Question);

            if (result == MessageBoxResult.Yes)
            {
                this.DialogResult = false;
                this.Close();
            }
        }

        protected override void OnClosed(EventArgs e)
        {
            _context?.Dispose();
            base.OnClosed(e);
        }

        private string GetSelectedWarehouseAddress()
        {
            if (AddressComboBox.SelectedValue is int warehouseID)
            {
                var warehouse = _context.Warehouses.FirstOrDefault(w => w.WarehouseID == warehouseID);
                if (warehouse != null)
                {
                    return warehouse.WarehouseName ?? warehouse.Address ?? string.Empty;
                }
            }
            return string.Empty;
        }
    }
}