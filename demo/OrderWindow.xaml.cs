using demo;
using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace demo

{
    public partial class OrderWindow : Window
    {
        private List<Orders> _allOrders;
        private string user_role, user_name;

        public OrderWindow(string user_role, string user_name)
        {
            InitializeComponent();
            this.user_name = user_name;
            this.user_role = user_role;

            if (user_role != "Администратор")
            {
                AddBtn.Visibility = Visibility.Collapsed;
            }

            LoadData();
            InitializeFilters();
        }

        private void DisplayOrders(List<Orders> orders)
        {
            if (OrderPanel == null) return;

            OrderPanel.Children.Clear();

            foreach (var order in orders ?? Enumerable.Empty<Orders>())
            {
                if (order == null) continue;

                var card = new OrderCard();
                card.Height = 150;
                card.Margin = new Thickness(5);
                card.SetOrderData(order);
                card.SetUserRole(user_role);
                card.OnEditRequested += EditOrder;
                card.OnDeleteRequested += DeleteOrder;

                OrderPanel.Children.Add(card);
            }
        }

        private void LoadData()
        {
            try
            {
                // Создаем новый контекст для загрузки свежих данных из БД
                // Это гарантирует, что мы получаем актуальные данные, включая только что добавленные заказы
                using (var loadContext = new ShoeStoreDBEntities())
                {
                    _allOrders = loadContext.Orders
                        .Include("Users")
                        .Include("Users.Roles")
                        .Include("OrderStatuses")
                        .Include("OrderItems")
                        .Include("OrderItems.Products")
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
                MessageBox.Show($"Ошибка загрузки данных: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void DeleteOrder(Orders orderToDelete)
        {
            if (orderToDelete == null)
            {
                MessageBox.Show("Заказ не выбран", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            if (user_role != "Администратор")
            {
                MessageBox.Show("У вас нет прав для удаления заказов", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            try
            {
                var result = MessageBox.Show(
                    $"Вы уверены, что хотите удалить заказ от {orderToDelete.OrderDate:dd.MM.yyyy}?",
                    "Подтверждение удаления",
                    MessageBoxButton.YesNo,
                    MessageBoxImage.Question);

                if (result == MessageBoxResult.Yes)
                {
                    // Используем новый контекст для удаления, чтобы избежать проблем с отслеживанием
                    using (var deleteContext = new ShoeStoreDBEntities())
                    {
                        var orderInContext = deleteContext.Orders
                            .Include("OrderItems")
                            .FirstOrDefault(o => o.OrderID == orderToDelete.OrderID);

                        if (orderInContext != null)
                        {
                            // Удаляем связи с товарами
                            if (orderInContext.OrderItems != null && orderInContext.OrderItems.Any())
                            {
                                deleteContext.OrderItems.RemoveRange(orderInContext.OrderItems);
                            }

                            deleteContext.Orders.Remove(orderInContext);
                            deleteContext.SaveChanges();

                            MessageBox.Show("Заказ успешно удален", "Успех",
                                MessageBoxButton.OK, MessageBoxImage.Information);

                            LoadData();
                        }
                        else
                        {
                            MessageBox.Show("Заказ не найден в базе данных", "Ошибка",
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
                MessageBox.Show($"Ошибка при сохранении изменений в базе данных: {dbEx.Message}",
                    "Ошибка базы данных", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при удалении заказа: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void InitializeFilters()
        {
            try
            {
                // Используем новый контекст для загрузки статусов
                using (var filterContext = new ShoeStoreDBEntities())
                {
                    // Загружаем статусы из таблицы OrderStatuses
                    var statuses = filterContext.OrderStatuses.ToList();
                    StatusFilterComboBox.Items.Clear();

                    var allStatusItem = new ComboBoxItem { Content = "Все статусы", Tag = null };
                    StatusFilterComboBox.Items.Add(allStatusItem);
                    StatusFilterComboBox.SelectedItem = allStatusItem;

                    foreach (var status in statuses)
                    {
                        StatusFilterComboBox.Items.Add(new ComboBoxItem
                        {
                            Content = status.StatusName,
                            Tag = status.StatusID
                        });
                    }

                    DateToPicker.SelectedDate = DateTime.Now;
                    DateFromPicker.SelectedDate = DateTime.Now.AddDays(-30);

                    SortComboBox.SelectedIndex = 0;
                }
            }
            catch (System.Data.SqlClient.SqlException sqlEx)
            {
                MessageBox.Show($"Ошибка подключения к базе данных: {sqlEx.Message}\nПроверьте подключение к SQL Server.",
                    "Ошибка подключения", MessageBoxButton.OK, MessageBoxImage.Error);
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка инициализации фильтров: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void ApplyFiltersAndSearch()
        {
            if (_allOrders == null) return;

            var filteredOrders = _allOrders.AsEnumerable();

            filteredOrders = ApplySearch(filteredOrders);
            filteredOrders = ApplyFilters(filteredOrders);
            filteredOrders = ApplySorting(filteredOrders);

            var resultList = filteredOrders.ToList();
            DisplayOrders(resultList);
            UpdateInfoText(resultList.Count);
        }

        private IEnumerable<Orders> ApplySearch(IEnumerable<Orders> orders)
        {
            var searchText = SearchTextBox?.Text?.ToLower();
            if (string.IsNullOrWhiteSpace(searchText))
                return orders;

            return orders.Where(o =>
                (o.Users != null && 
                    ($"{o.Users.FirstName} {o.Users.LastName} {o.Users.MiddleName}".ToLower().Contains(searchText))) ||
                (o.Comment?.ToLower().Contains(searchText) ?? false) ||
                (o.OrderStatuses?.StatusName?.ToLower().Contains(searchText) ?? false) ||
                (o.OrderItems != null && o.OrderItems.Any(oi => 
                    oi.Products != null && 
                    (oi.Products.Name?.ToLower().Contains(searchText) ?? false))));
        }

        private IEnumerable<Orders> ApplyFilters(IEnumerable<Orders> orders)
        {
            if (StatusFilterComboBox.SelectedItem is ComboBoxItem selectedItem && selectedItem.Tag is int statusID)
            {
                orders = orders.Where(o => o.StatusID == statusID);
            }

            if (DateFromPicker.SelectedDate.HasValue)
            {
                orders = orders.Where(o => o.OrderDate >= DateFromPicker.SelectedDate.Value);
            }

            if (DateToPicker.SelectedDate.HasValue)
            {
                var endDate = DateToPicker.SelectedDate.Value.AddDays(1).AddSeconds(-1);
                orders = orders.Where(o => o.OrderDate <= endDate);
            }

            return orders;
        }

        private IEnumerable<Orders> ApplySorting(IEnumerable<Orders> orders)
        {
            var selectedSort = (SortComboBox.SelectedItem as ComboBoxItem)?.Tag?.ToString();

            switch (selectedSort)
            {
                case "order_date_desc":
                    return orders.OrderByDescending(o => o.OrderDate);
                case "order_date_asc":
                    return orders.OrderBy(o => o.OrderDate);
                case "client_asc":
                    return orders.OrderBy(o => o.Users != null 
                        ? $"{o.Users.FirstName} {o.Users.LastName}" 
                        : string.Empty);
                case "client_desc":
                    return orders.OrderByDescending(o => o.Users != null 
                        ? $"{o.Users.FirstName} {o.Users.LastName}" 
                        : string.Empty);
                case "status_asc":
                    return orders.OrderBy(o => o.OrderStatuses?.StatusName ?? string.Empty);
                default:
                    return orders.OrderByDescending(o => o.OrderDate);
            }
        }

        private void UpdateInfoText(int count)
        {
            var totalCount = _allOrders?.Count ?? 0;
            // Можно добавить обновление текстового элемента, если он есть в XAML
            // InfoTextBlock.Text = $"Показано: {count} из {totalCount}";
        }

        private void SearchTextBox_TextChanged(object sender, TextChangedEventArgs e)
        {
            ApplyFiltersAndSearch();
        }

        private void SortComboBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            ApplyFiltersAndSearch();
        }

        private void FilterComboBox_SelectionChanged(object sender, SelectionChangedEventArgs e)
        {
            ApplyFiltersAndSearch();
        }

        private void DateFilter_Changed(object sender, SelectionChangedEventArgs e)
        {
            ApplyFiltersAndSearch();
        }

        private void ClearFiltersBtn_Click(object sender, RoutedEventArgs e)
        {
            SearchTextBox.Text = string.Empty;
            StatusFilterComboBox.SelectedIndex = 0;
            DateToPicker.SelectedDate = DateTime.Now;
            DateFromPicker.SelectedDate = DateTime.Now.AddDays(-30);
            SortComboBox.SelectedIndex = 0;
            ApplyFiltersAndSearch();
        }

        private void ExitBtn_Click(object sender, RoutedEventArgs e)
        {
            new SelectWindow(this.user_role, this.user_name).Show();
            this.Close();
        }

        private void AddBtn_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                // Защита от множественного открытия
                AddBtn.IsEnabled = false;

                var editWindow = new EditOrderWindow(null, user_role, user_name);
                editWindow.Owner = this; // Делаем текущее окно владельцем
                
                // Проверяем результат диалога - обновляем данные только если заказ был сохранен
                bool? dialogResult = editWindow.ShowDialog();
                
                if (dialogResult == true)
                {
                    // Заказ был успешно сохранен, обновляем данные
                    LoadData();
                }
                
                // Включаем кнопку обратно
                AddBtn.IsEnabled = true;
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при открытии формы добавления: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
                AddBtn.IsEnabled = true; // Включаем кнопку в случае ошибки
            }
        }

        private void EditOrder(Orders orderToEdit)
        {
            if (user_role != "Администратор")
            {
                MessageBox.Show("У вас нет прав для редактирования заказов", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            try
            {
                var editWindow = new EditOrderWindow(orderToEdit, user_role, user_name);
                editWindow.Owner = this;
                
                // Проверяем результат диалога - обновляем данные только если заказ был сохранен
                bool? dialogResult = editWindow.ShowDialog();
                
                if (dialogResult == true)
                {
                    // Заказ был успешно сохранен, обновляем данные
                    LoadData();
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при открытии формы редактирования: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private void DeleteBtn_Click(object sender, RoutedEventArgs e)
        {
            MessageBox.Show("Для удаления используйте кнопку удаления на карточке заказа", "Информация",
                MessageBoxButton.OK, MessageBoxImage.Information);
        }

        protected override void OnClosed(EventArgs e)
        {
            base.OnClosed(e);
        }
    }
}