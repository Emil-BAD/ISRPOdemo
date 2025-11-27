using System;
using System.Linq;
using System.Windows;
using Microsoft.Win32;
using System.Data.Entity;
using demo;
using System.Windows.Controls;

namespace demo
{
    public partial class EditProductWindow : Window
    {
        private ShoeStoreDBEntities _context;
        private Products _currentProduct;
        private bool _isNewProduct;
        private string _imagePath;

        public EditProductWindow(Products productToEdit = null, string user_role = "", string user_name = "")
        {
            InitializeComponent();
            _context = new ShoeStoreDBEntities();
            _currentProduct = productToEdit;
            _isNewProduct = productToEdit == null;

            InitializeForm();
        }

        private void InitializeForm()
        {
            try
            {
                // Загружаем данные для комбобоксов
                CategoryComboBox.ItemsSource = _context.Categories.ToList();
                ManufacturerComboBox.ItemsSource = _context.Manufacturers.ToList();
                SupplierComboBox.ItemsSource = _context.Suppliers.ToList();

            // Устанавливаем свойства для отображения и выбора значений
            CategoryComboBox.DisplayMemberPath = "CategoryName";
            CategoryComboBox.SelectedValuePath = "CategoryID";

            ManufacturerComboBox.DisplayMemberPath = "Name";
            ManufacturerComboBox.SelectedValuePath = "ManufacturerID";

            SupplierComboBox.DisplayMemberPath = "Name";
            SupplierComboBox.SelectedValuePath = "SupplierID";

            // Заполняем ComboBox для гендера
            GenderComboBox.Items.Add(new { Value = "M", Display = "Мужской" });
            GenderComboBox.Items.Add(new { Value = "F", Display = "Женский" });
            GenderComboBox.Items.Add(new { Value = "U", Display = "Унисекс" });
            GenderComboBox.DisplayMemberPath = "Display";
            GenderComboBox.SelectedValuePath = "Value";

            if (_isNewProduct)
            {
                Title = "Добавление нового товара";
                _currentProduct = new Products();
                DiscountTextBox.Text = "0";
                CountTextBox.Text = "0";

                // Устанавливаем значения по умолчанию
                if (ManufacturerComboBox.Items.Count > 0)
                    ManufacturerComboBox.SelectedIndex = 0;
                if (CategoryComboBox.Items.Count > 0)
                    CategoryComboBox.SelectedIndex = 0;
                if (SupplierComboBox.Items.Count > 0)
                    SupplierComboBox.SelectedIndex = 0;
                // Гендер по умолчанию - не выбран
                GenderComboBox.SelectedIndex = -1;
            }
            else
            {
                Title = "Редактирование товара";

                // Загружаем полные данные товара
                _currentProduct = _context.Products
                    .Include(p => p.Categories)
                    .Include(p => p.Suppliers)
                    .Include(p => p.Stock)
                    .Include(p => p.ProductImages)
                    .FirstOrDefault(p => p.ProductID == _currentProduct.ProductID);

                if (_currentProduct == null)
                {
                    MessageBox.Show("Товар не найден в базе данных");
                    this.Close();
                    return;
                }

                ArticleTextBox.Text = _currentProduct.SKU;
                NameTextBox.Text = _currentProduct.Name;
                DescriptionTextBox.Text = _currentProduct.Description;

                // Устанавливаем выбранные значения
                ManufacturerComboBox.SelectedValue = _currentProduct.ManufacturerID;

                // Устанавливаем категорию
                if (_currentProduct.Categories != null)
                {
                    CategoryComboBox.SelectedValue = _currentProduct.CategoryID;
                }
                else if (CategoryComboBox.Items.Count > 0)
                {
                    CategoryComboBox.SelectedIndex = 0;
                }

                // Устанавливаем поставщика
                if (_currentProduct.Suppliers != null)
                {
                    SupplierComboBox.SelectedValue = _currentProduct.SupplierID;
                }
                else if (SupplierComboBox.Items.Count > 0)
                {
                    SupplierComboBox.SelectedIndex = 0;
                }

                PriceTextBox.Text = _currentProduct.BasePrice.ToString();
                // Получаем активную скидку
                var activeDiscount = _currentProduct.Discounts?.FirstOrDefault(d => d.IsActive);
                DiscountTextBox.Text = activeDiscount?.DiscountPercent.ToString() ?? "0";
                // Суммируем количество на всех складах
                int totalStock = _currentProduct.Stock?.Sum(s => s.Quantity) ?? 0;
                CountTextBox.Text = totalStock.ToString();
                UnitTextBox.Text = _currentProduct.Units?.UnitName;
                // Получаем первое изображение
                var firstImage = _currentProduct.ProductImages?.FirstOrDefault();
                _imagePath = firstImage?.ImagePath;
                ImagePathText.Text = _imagePath ?? "Не выбрано";
                
                // Устанавливаем гендер
                if (!string.IsNullOrEmpty(_currentProduct.Gender))
                {
                    GenderComboBox.SelectedValue = _currentProduct.Gender;
                }
            }
            }
            catch (System.Data.SqlClient.SqlException sqlEx)
            {
                MessageBox.Show($"Ошибка подключения к базе данных: {sqlEx.Message}\nПроверьте подключение к SQL Server.",
                    "Ошибка подключения", MessageBoxButton.OK, MessageBoxImage.Error);
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при загрузке данных: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void BrowseImageBtn_Click(object sender, RoutedEventArgs e)
        {
            var openFileDialog = new OpenFileDialog();
            openFileDialog.Filter = "Image files (*.jpg;*.jpeg;*.png;*.bmp)|*.jpg;*.jpeg;*.png;*.bmp|All files (*.*)|*.*";

            if (openFileDialog.ShowDialog() == true)
            {
                _imagePath = System.IO.Path.GetFileName(openFileDialog.FileName);
                ImagePathText.Text = _imagePath;

                // Копируем изображение в папку Images
                try
                {
                    var imagesFolder = System.IO.Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Images");
                    if (!System.IO.Directory.Exists(imagesFolder))
                    {
                        System.IO.Directory.CreateDirectory(imagesFolder);
                    }

                    var destinationPath = System.IO.Path.Combine(imagesFolder, _imagePath);
                    System.IO.File.Copy(openFileDialog.FileName, destinationPath, true);
                }
                catch (Exception ex)
                {
                    MessageBox.Show($"Ошибка при копировании изображения: {ex.Message}");
                }
            }
        }

        private void SaveBtn_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                // Валидация обязательных полей
                if (string.IsNullOrWhiteSpace(NameTextBox.Text) ||
                    string.IsNullOrWhiteSpace(PriceTextBox.Text) ||
                    string.IsNullOrWhiteSpace(CountTextBox.Text) ||
                    string.IsNullOrWhiteSpace(UnitTextBox.Text))
                {
                    MessageBox.Show("Заполните обязательные поля: Название, Цена, Количество, Единица измерения");
                    return;
                }

                // Валидация числовых полей
                if (!decimal.TryParse(PriceTextBox.Text, out decimal price) || price < 0)
                {
                    MessageBox.Show("Введите корректную цену");
                    return;
                }

                if (!int.TryParse(CountTextBox.Text, out int count) || count < 0)
                {
                    MessageBox.Show("Введите корректное количество");
                    return;
                }

                if (!int.TryParse(DiscountTextBox.Text, out int discount) || discount < 0 || discount > 100)
                {
                    MessageBox.Show("Скидка должна быть от 0 до 100%");
                    return;
                }

                // Проверка выбранных значений в комбобоксах
                if (ManufacturerComboBox.SelectedValue == null)
                {
                    MessageBox.Show("Выберите производителя");
                    return;
                }

                if (CategoryComboBox.SelectedValue == null)
                {
                    MessageBox.Show("Выберите категорию");
                    return;
                }

                if (SupplierComboBox.SelectedValue == null)
                {
                    MessageBox.Show("Выберите поставщика");
                    return;
                }

                // Получаем выбранные значения
                int categoryId = (int)CategoryComboBox.SelectedValue;
                int? manufacturerId = (int?)ManufacturerComboBox.SelectedValue;
                int? supplierId = (int?)SupplierComboBox.SelectedValue;
                
                // Получаем UnitID (нужно будет добавить комбобокс для Units или использовать значение по умолчанию)
                // Для упрощения используем первый доступный Unit
                int unitId = _context.Units.FirstOrDefault()?.UnitID ?? 1;

                // Заполняем данные
                if (_isNewProduct)
                {
                    // Генерируем уникальный SKU
                    string newSKU;
                    do
                    {
                        newSKU = Guid.NewGuid().ToString().Substring(0, 10);
                    }
                    while (_context.Products.Any(p => p.SKU == newSKU));
                    
                    _currentProduct = new Products
                    {
                        SKU = newSKU,
                        Name = NameTextBox.Text.Trim(),
                        Description = DescriptionTextBox.Text?.Trim(),
                        BasePrice = price,
                        CategoryID = categoryId,
                        ManufacturerID = manufacturerId,
                        SupplierID = supplierId,
                        UnitID = unitId,
                        IsActive = true,
                        CreatedAt = DateTime.Now,
                        Gender = GenderComboBox.SelectedValue?.ToString()
                    };
                    
                    _context.Products.Add(_currentProduct);
                    _context.SaveChanges(); // Сохраняем, чтобы получить ProductID
                    
                    // Добавляем скидку, если указана
                    if (discount > 0)
                    {
                        var newDiscount = new Discounts
                        {
                            ProductID = _currentProduct.ProductID,
                            DiscountPercent = discount,
                            StartDate = DateTime.Now,
                            EndDate = DateTime.Now.AddMonths(1),
                            IsActive = true
                        };
                        _context.Discounts.Add(newDiscount);
                    }
                    
                    // Добавляем остаток на складе (используем первый склад)
                    var firstWarehouse = _context.Warehouses.FirstOrDefault();
                    if (firstWarehouse != null && count > 0)
                    {
                        var stock = new Stock
                        {
                            ProductID = _currentProduct.ProductID,
                            WarehouseID = firstWarehouse.WarehouseID,
                            Quantity = count,
                            LastUpdated = DateTime.Now
                        };
                        _context.Stock.Add(stock);
                    }
                    
                    // Добавляем изображение, если выбрано
                    if (!string.IsNullOrEmpty(_imagePath))
                    {
                        var productImage = new ProductImages
                        {
                            ProductID = _currentProduct.ProductID,
                            ImagePath = _imagePath,
                            IsMain = true,
                            CreatedAt = DateTime.Now
                        };
                        _context.ProductImages.Add(productImage);
                    }
                }
                else
                {
                    // Убеждаемся, что товар отслеживается контекстом
                    var existingProduct = _context.Products
                        .Include(p => p.Stock)
                        .Include(p => p.Discounts)
                        .Include(p => p.ProductImages)
                        .FirstOrDefault(p => p.ProductID == _currentProduct.ProductID);

                    if (existingProduct != null)
                    {
                        // Обновляем свойства существующего товара
                        existingProduct.Name = NameTextBox.Text.Trim();
                        existingProduct.Description = DescriptionTextBox.Text?.Trim();
                        existingProduct.BasePrice = price;
                        existingProduct.CategoryID = categoryId;
                        existingProduct.ManufacturerID = manufacturerId;
                        existingProduct.SupplierID = supplierId;
                        existingProduct.Gender = GenderComboBox.SelectedValue?.ToString();

                        // Обновляем скидку
                        var activeDiscount = existingProduct.Discounts?.FirstOrDefault(d => d.IsActive);
                        if (discount > 0)
                        {
                            if (activeDiscount != null)
                            {
                                activeDiscount.DiscountPercent = discount;
                                activeDiscount.StartDate = DateTime.Now;
                                activeDiscount.EndDate = DateTime.Now.AddMonths(1);
                            }
                            else
                            {
                                var newDiscount = new Discounts
                                {
                                    ProductID = existingProduct.ProductID,
                                    DiscountPercent = discount,
                                    StartDate = DateTime.Now,
                                    EndDate = DateTime.Now.AddMonths(1),
                                    IsActive = true
                                };
                                _context.Discounts.Add(newDiscount);
                            }
                        }
                        else if (activeDiscount != null)
                        {
                            activeDiscount.IsActive = false;
                        }
                        
                        // Обновляем остаток на складе
                        var firstWarehouse = _context.Warehouses.FirstOrDefault();
                        if (firstWarehouse != null)
                        {
                            var stock = existingProduct.Stock?.FirstOrDefault(s => s.WarehouseID == firstWarehouse.WarehouseID);
                            if (stock != null)
                            {
                                stock.Quantity = count;
                                stock.LastUpdated = DateTime.Now;
                            }
                            else if (count > 0)
                            {
                                var newStock = new Stock
                                {
                                    ProductID = existingProduct.ProductID,
                                    WarehouseID = firstWarehouse.WarehouseID,
                                    Quantity = count,
                                    LastUpdated = DateTime.Now
                                };
                                _context.Stock.Add(newStock);
                            }
                        }
                        
                        // Обновляем изображение
                        if (!string.IsNullOrEmpty(_imagePath))
                        {
                            var mainImage = existingProduct.ProductImages?.FirstOrDefault(img => img.IsMain);
                            if (mainImage != null)
                            {
                                mainImage.ImagePath = _imagePath;
                            }
                            else
                            {
                                var productImage = new ProductImages
                                {
                                    ProductID = existingProduct.ProductID,
                                    ImagePath = _imagePath,
                                    IsMain = true,
                                    CreatedAt = DateTime.Now
                                };
                                _context.ProductImages.Add(productImage);
                            }
                        }
                    }
                    else
                    {
                        MessageBox.Show("Товар не найден в базе данных", "Ошибка",
                            MessageBoxButton.OK, MessageBoxImage.Error);
                        return;
                    }
                }

                _context.SaveChanges();
                MessageBox.Show("Данные сохранены успешно", "Успех",
                    MessageBoxButton.OK, MessageBoxImage.Information);
                this.Close();
            }
            catch (System.Data.SqlClient.SqlException sqlEx)
            {
                MessageBox.Show($"Ошибка подключения к базе данных: {sqlEx.Message}\nПроверьте подключение к SQL Server.",
                    "Ошибка подключения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            catch (System.Data.Entity.Infrastructure.DbUpdateException dbEx)
            {
                MessageBox.Show($"Ошибка при сохранении изменений в базе данных: {dbEx.Message}",
                    "Ошибка базы данных", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при сохранении: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void CancelBtn_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        protected override void OnClosed(EventArgs e)
        {
            _context?.Dispose();
            base.OnClosed(e);
        }
    }
}