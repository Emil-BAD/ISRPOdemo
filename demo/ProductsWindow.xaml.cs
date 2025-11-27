using demo;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace demo
{
    public partial class ProductsWindow : Window
    {
        private string user_role, user_name;
        private List<Products> allProducts;

        public ProductsWindow(string user_role = "guest", string user_name = "guest")
        {
            InitializeComponent();
            this.user_role = user_role;
            this.user_name = user_name;

            if (user_role != "Администратор")
            {
                AddProductBtn.Visibility = Visibility.Collapsed;
            }

            if (user_role == "guest")
            {
                SortBorder.Visibility = Visibility.Collapsed;
            }

            LoadProducts();

            FilterFunction.SelectionChanged += FilterFunction_SelectionChanged;
            SortedFunction.SelectionChanged += SortedFunction_SelectionChanged;
            SearchProduct.TextChanged += SearchProduct_TextChanged;
        }

        private void LoadProducts()
        {
            try
            {
                using (var context = new ShoeStoreDBEntities())
                {
                    allProducts = context.Products
                        .Include("Manufacturers")
                        .Include("Categories")
                        .Include("Suppliers")
                        .Include("OrderItems")
                        .Include("Stock")
                        .ToList();

                    ApplyFiltersAndSearch();
                }
            }
            catch (System.Data.SqlClient.SqlException sqlEx)
            {
                MessageBox.Show($"Ошибка подключения к базе данных: {sqlEx.Message}\nПроверьте подключение к SQL Server.",
                    "Ошибка подключения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при загрузке товаров: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void ApplyFiltersAndSearch()
        {
            if (allProducts == null) return;

            var filteredProducts = allProducts.AsEnumerable();

            var searchText = SearchProduct?.Text?.ToLower() ?? "";
            if (!string.IsNullOrWhiteSpace(searchText))
            {
                filteredProducts = filteredProducts.Where(p =>
                    (p.Name?.ToLower().Contains(searchText) ?? false) ||
                    (p.Description != null && p.Description.ToLower().Contains(searchText)) ||
                    (p.SKU?.ToLower().Contains(searchText) ?? false)
                );
            }

            if (FilterFunction?.SelectedItem is ComboBoxItem selectedItem)
            {
                string filterText = selectedItem.Content?.ToString() ?? "";
                switch (filterText)
                {
                    case "Мужской":
                        filteredProducts = filteredProducts.Where(p => p.Gender == "M");
                        break;
                    case "Женский":
                        filteredProducts = filteredProducts.Where(p => p.Gender == "F");
                        break;
                    case "Унисекс":
                        filteredProducts = filteredProducts.Where(p => p.Gender == "U");
                        break;
                    // "Все товары" - не фильтруем
                }
            }

            filteredProducts = ApplySorting(filteredProducts);

            DisplayProducts(filteredProducts.ToList());
        }

        private IEnumerable<Products> ApplySorting(IEnumerable<Products> products)
        {
            switch (SortedFunction.SelectedIndex)
            {
                case 1: // По убыванию цены
                    return products.OrderByDescending(p => p.BasePrice);
                case 2: // По возрастанию цены
                    return products.OrderBy(p => p.BasePrice);
                case 3: // По количеству на складе
                    return products.OrderByDescending(p => p.Stock != null ? p.Stock.Sum(s => s.Quantity) : 0);
                default: // По умолчанию (0)
                    return products.OrderBy(p => p.Name);
            }
        }

        private void DisplayProducts(List<Products> products)
        {
            if (ProductsPanel == null) return;

            ProductsPanel.Children.Clear();

            foreach (var product in products ?? Enumerable.Empty<Products>())
            {
                if (product == null) continue;

                string categoryName = product.Categories?.CategoryName ?? "Без категории";
                string supplierName = product.Suppliers?.Name ?? "Не указан";

                var card = new CardProduct();

                // Фиксируем размеры карточки для одного столбца
                card.Width = 800;
                card.Height = 180;
                card.Margin = new Thickness(5);
                card.HorizontalAlignment = HorizontalAlignment.Center;

                card.SetProductData(product, categoryName, supplierName);
                card.SetUserRole(user_role);
                card.OnEditRequested += EditProduct;
                card.OnDeleteRequested += DeleteProduct;

                ProductsPanel.Children.Add(card);
            }
        }

        private void FilterFunction_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            ApplyFiltersAndSearch();
        }

        private void SortedFunction_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            ApplyFiltersAndSearch();
        }

        private void SearchProduct_TextChanged(object sender, TextChangedEventArgs e)
        {
            ApplyFiltersAndSearch();
        }

        private void EditProduct(Products productToEdit)
        {
            if (user_role != "Администратор")
            {
                MessageBox.Show("У вас нет прав для редактирования товаров", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            try
            {
                var editWindow = new EditProductWindow(productToEdit, user_role, user_name);
                editWindow.Owner = this;
                editWindow.Closed += (s, args) => LoadProducts();
                editWindow.ShowDialog();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при открытии формы редактирования: {ex.Message}");
            }
        }

        private void DeleteProduct(Products productToDelete)
        {
            if (productToDelete == null)
            {
                MessageBox.Show("Товар не выбран", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            if (user_role != "Администратор")
            {
                MessageBox.Show("У вас нет прав для удаления товаров", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            try
            {
                using (var context = new ShoeStoreDBEntities())
                {
                    // Проверяем, есть ли товар в заказах
                    bool isInOrder = context.OrderItems
                        .Any(op => op.ProductID == productToDelete.ProductID);

                    if (isInOrder)
                    {
                        MessageBox.Show(
                            "Невозможно удалить товар, который присутствует в заказах. " +
                            "Сначала удалите товар из всех заказов.",
                            "Ошибка удаления",
                            MessageBoxButton.OK,
                            MessageBoxImage.Error);
                        return;
                    }

                    var result = MessageBox.Show(
                        $"Вы уверены, что хотите удалить товар {productToDelete.Name ?? "неизвестный товар"}?",
                        "Подтверждение удаления",
                        MessageBoxButton.YesNo,
                        MessageBoxImage.Question);

                    if (result == MessageBoxResult.Yes)
                    {
                        var productInContext = context.Products
                            .Include("OrderItems")
                            .Include("Discounts")
                            .Include("ProductImages")
                            .Include("Stock")
                            .FirstOrDefault(p => p.ProductID == productToDelete.ProductID);

                        if (productInContext != null)
                        {
                            // Удаляем скидки
                            if (productInContext.Discounts != null && productInContext.Discounts.Any())
                            {
                                context.Discounts.RemoveRange(productInContext.Discounts);
                            }

                            // Удаляем изображения
                            if (productInContext.ProductImages != null && productInContext.ProductImages.Any())
                            {
                                context.ProductImages.RemoveRange(productInContext.ProductImages);
                            }

                            // Удаляем связи с заказами (если они есть, хотя мы уже проверили выше)
                            if (productInContext.OrderItems != null && productInContext.OrderItems.Any())
                            {
                                context.OrderItems.RemoveRange(productInContext.OrderItems);
                            }

                            // Удаляем остатки на складе
                            if (productInContext.Stock != null && productInContext.Stock.Any())
                            {
                                context.Stock.RemoveRange(productInContext.Stock);
                            }

                            // Удаляем сам товар
                            context.Products.Remove(productInContext);
                            
                            // Сохраняем изменения
                            context.SaveChanges();

                            MessageBox.Show("Товар успешно удален", "Успех",
                                MessageBoxButton.OK, MessageBoxImage.Information);

                            LoadProducts();
                        }
                        else
                        {
                            MessageBox.Show("Товар не найден в базе данных", "Ошибка",
                                MessageBoxButton.OK, MessageBoxImage.Error);
                        }
                    }
                }
            }
            catch (System.Data.SqlClient.SqlException sqlEx)
            {
                MessageBox.Show($"Ошибка подключения к базе данных: {sqlEx.Message}\nПроверьте подключение к SQL Server.",
                    "Ошибка подключения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            catch (System.Data.Entity.Infrastructure.DbUpdateException dbEx)
            {
                string errorMessage = "Ошибка при сохранении изменений в базе данных.\n";
                
                // Получаем внутреннее исключение для более детальной информации
                var innerException = dbEx.InnerException;
                if (innerException != null)
                {
                    errorMessage += $"Детали: {innerException.Message}";
                    
                    // Если это SQL исключение, показываем номер ошибки
                    var sqlEx = innerException as System.Data.SqlClient.SqlException;
                    if (sqlEx != null)
                    {
                        errorMessage += $"\nКод ошибки SQL: {sqlEx.Number}";
                        
                        // Обработка специфичных ошибок
                        if (sqlEx.Number == 547) // Foreign key constraint
                        {
                            errorMessage += "\n\nТовар не может быть удален, так как он используется в других записях базы данных.";
                        }
                    }
                }
                else
                {
                    errorMessage += dbEx.Message;
                }
                
                MessageBox.Show(errorMessage,
                    "Ошибка базы данных", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при удалении товара: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void AddProductBtn_Click(object sender, RoutedEventArgs e)
        {
            if (user_role != "Администратор")
            {
                MessageBox.Show("У вас нет прав для добавления товаров", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            try
            {
                var editWindow = new EditProductWindow(null, user_role, user_name);
                editWindow.Owner = this;
                editWindow.Closed += (s, args) => LoadProducts();
                editWindow.ShowDialog();
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при открытии формы добавления: {ex.Message}");
            }
        }

        private void ExitBtn_Click(object sender, RoutedEventArgs e)
        {
            if(user_role == "guest")
            {
                new MainWindow().Show();
                Close();
            }
            else
            {
                new SelectWindow(user_role, user_name).Show();
                Close();
            }
            
        }
    }
}