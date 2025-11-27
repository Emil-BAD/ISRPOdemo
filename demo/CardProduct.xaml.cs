using demo;
using System;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;

namespace demo
{
    public partial class CardProduct : UserControl
    {
        public event Action<Products> OnEditRequested;
        public event Action<Products> OnDeleteRequested;
        private Products _currentProduct;

        public CardProduct()
        {
            InitializeComponent();
        }

        public void SetProductData(Products product, string categoryName = "", string supplierName = "")
        {
            if (product == null) return;

            _currentProduct = product;

            // Получаем первое изображение из коллекции ProductImages
            var firstImage = product.ProductImages?.FirstOrDefault();
            if (firstImage != null && !string.IsNullOrEmpty(firstImage.ImagePath))
            {
                try
                {
                    ImageProduct.Source = new System.Windows.Media.Imaging.BitmapImage(
                        new Uri($"/Images/{firstImage.ImagePath}", UriKind.Relative));
                }
                catch
                {
                    try
                    {
                        ImageProduct.Source = new System.Windows.Media.Imaging.BitmapImage(
                            new Uri("/Images/image.jpg", UriKind.Relative));
                    }
                    catch
                    {
                        // Изображение не загружено, используем значение по умолчанию
                    }
                }
            }

            ProductTitle.Text = $"{categoryName ?? "Без категории"} | {product.Name ?? "Без названия"}";
            ProductDescription.Text = $"Описание товара: {product.Description ?? "Нет описания"}";
            ProductManufacturer.Text = $"Производитель: {product.Manufacturers?.Name ?? "Не указан"}";
            ProductSupplier.Text = $"Поставщик: {supplierName ?? "Не указан"}";
            
            // Отображаем гендер на русском языке
            string genderText = GetGenderText(product.Gender);
            if (!string.IsNullOrEmpty(genderText))
            {
                // Добавляем гендер в описание товара
                if (!string.IsNullOrEmpty(ProductDescription.Text) && ProductDescription.Text != "Описание товара: Нет описания")
                {
                    ProductDescription.Text += $"\nГендер: {genderText}";
                }
                else
                {
                    ProductDescription.Text = $"Гендер: {genderText}";
                }
            }

            // Получаем активную скидку
            var activeDiscount = product.Discounts?.FirstOrDefault(d => d.IsActive && 
                d.StartDate <= DateTime.Now && d.EndDate >= DateTime.Now);
            decimal discountPercent = activeDiscount?.DiscountPercent ?? 0;
            int totalStock = product.Stock?.Sum(s => s.Quantity) ?? 0;

            // Цена и скидка
            if (discountPercent > 0)
            {
                decimal discountedPrice = product.BasePrice * (1 - discountPercent / 100.0m);
                OldPrice.Text = $"{product.BasePrice:N0} руб";
                OldPrice.Visibility = Visibility.Visible;
                CurrentPrice.Text = $"{discountedPrice:N0} руб";
                CurrentPrice.Foreground = Brushes.Red;
            }
            else
            {
                OldPrice.Visibility = Visibility.Collapsed;
                CurrentPrice.Text = $"{product.BasePrice:N0} руб";
                CurrentPrice.Foreground = Brushes.Black;
            }

            ProductUnit.Text = $"Единица измерения: {product.Units?.UnitName ?? "Не указана"}";
            ProductStock.Text = $"Количество на складе: {totalStock}";

            if (discountPercent > 15)
            {
                DiscountText.Text = $"Действующая скидка {discountPercent}%";
                DiscountBorder.Background = new SolidColorBrush(Color.FromRgb(0x2E, 0x8B, 0x57));
                DiscountText.Foreground = Brushes.White;
            }
            else if (discountPercent > 0)
            {
                DiscountText.Text = $"Действующая скидка {discountPercent}%";
                DiscountBorder.Background = Brushes.LightGreen;
                DiscountText.Foreground = Brushes.Black;
            }
            else
            {
                DiscountText.Text = "Действующая скидка 0%";
                DiscountBorder.Background = Brushes.White;
                DiscountText.Foreground = Brushes.Black;
            }

            if (totalStock == 0)
            {
                ProductStock.Foreground = Brushes.LightBlue;
                ProductStock.FontWeight = FontWeights.Bold;
                this.Background = new SolidColorBrush(Color.FromArgb(30, 173, 216, 230)); 
                this.BorderBrush = Brushes.LightBlue;
                this.BorderThickness = new Thickness(5);
            }
        }

        public void SetUserRole(string userRole)
        {
            if (userRole == "Администратор")
            {
                EditBtn.Visibility = Visibility.Visible;
                DeleteBtn.Visibility = Visibility.Visible;
            }
        }

        private void EditBtn_Click(object sender, RoutedEventArgs e)
        {
            OnEditRequested?.Invoke(_currentProduct);
        }

        private void DeleteBtn_Click(object sender, RoutedEventArgs e)
        {
            var result = MessageBox.Show(
                $"Вы уверены, что хотите удалить товар {_currentProduct?.Name}?",
                "Подтверждение удаления",
                MessageBoxButton.YesNo,
                MessageBoxImage.Question);

            if (result == MessageBoxResult.Yes)
            {
                OnDeleteRequested?.Invoke(_currentProduct);
            }
        }

        /// <summary>
        /// Преобразует код гендера в русский текст
        /// </summary>
        private string GetGenderText(string gender)
        {
            if (string.IsNullOrEmpty(gender))
                return null;

            switch (gender.ToUpper())
            {
                case "M":
                    return "Мужской";
                case "F":
                    return "Женский";
                case "U":
                    return "Унисекс";
                default:
                    return null;
            }
        }
    }
}