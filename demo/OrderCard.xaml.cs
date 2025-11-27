using demo;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace demo
{
    public partial class OrderCard : UserControl
    {
        public event Action<Orders> OnEditRequested;
        public event Action<Orders> OnDeleteRequested;

        private Orders _currentOrder;

        public OrderCard()
        {
            InitializeComponent();
        }

        public void SetOrderData(Orders order)
        {
            if (order == null) return;

            _currentOrder = order;

            string productInfo = "Товар не указан";

            var firstOrderItem = order.OrderItems?.FirstOrDefault();
            if (firstOrderItem?.Products != null)
            {
                var product = firstOrderItem.Products;
                productInfo = $"ID: {product.SKU ?? "N/A"} - {product.Name ?? "Без названия"}";
            }

            string statusName = order.OrderStatuses?.StatusName ?? "Не указан";
            string clientName = order.Users != null 
                ? $"{order.Users.FirstName ?? ""} {order.Users.LastName ?? ""} {order.Users.MiddleName ?? ""}".Trim()
                : $"Клиент ID: {order.UserID}";
            if (string.IsNullOrEmpty(clientName))
                clientName = "Не указан";

            ProductArticle.Text = $"Товар: {productInfo}";
            OrderStatus.Text = $"Статус: {statusName}";
            OrderAddress.Text = $"Комментарий: {order.Comment ?? "Не указан"}";
            OrderDate.Text = $"Дата заказа: {order.OrderDate:dd.MM.yyyy}";

            DateOfIssue.Text = $"Создан: {order.CreatedAt:dd.MM.yyyy}";
        }

        public void SetUserRole(string userRole)
        {
            if (userRole != "Администратор")
            {
                EditOrderBtn.Visibility = Visibility.Collapsed;
                DeleteOrderBtn.Visibility = Visibility.Collapsed;
            }
        }

        private void EditOrderBtn_Click(object sender, RoutedEventArgs e)
        {
            OnEditRequested?.Invoke(_currentOrder);
        }

        private void DeleteOrderBtn_Click(object sender, RoutedEventArgs e)
        {
            var result = MessageBox.Show(
                $"Вы уверены, что хотите удалить заказ от {_currentOrder.OrderDate:dd.MM.yyyy}?",
                "Подтверждение удаления",
                MessageBoxButton.YesNo,
                MessageBoxImage.Question);

            if (result == MessageBoxResult.Yes)
            {
                OnDeleteRequested?.Invoke(_currentOrder);
            }
        }

    }
}