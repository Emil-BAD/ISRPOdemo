using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;
using System.Data.Entity;
using System.Security.Cryptography;
using demo;

namespace demo
{
    public partial class MainWindow : Window
    {
        string user_role = "guest";
        string user_name;

        public MainWindow()
        {
            InitializeComponent();
        }

        private void ExitBtn_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }

        private void Button_Click(object sender, RoutedEventArgs e)
        {
            new ProductsWindow(user_role).Show();
            this.Close();
        }

        private void SignUpBtn_Click(object sender, RoutedEventArgs e)
        {
            string login = LoginBlock.Text.Trim();
            string password = PasswordBlock.Password.Trim(); 

            if (string.IsNullOrEmpty(login) || string.IsNullOrEmpty(password))
            {
                MessageBox.Show("Введите логин и пароль", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Warning);
                return;
            }

            try
            {
                var (userRole, fullName) = AuthenticateUser(login, password);

                if (userRole != "guest")
                {
                    user_role = userRole;
                    user_name = fullName;

                    new SelectWindow(userRole, user_name).Show();
                    this.Close();
                }
                else
                {
                    MessageBox.Show("Неверный логин или пароль", "Ошибка авторизации",
                        MessageBoxButton.OK, MessageBoxImage.Error);
                }
            }
            catch (Exception ex)
            {
                MessageBox.Show($"Ошибка при авторизации: {ex.Message}", "Ошибка",
                    MessageBoxButton.OK, MessageBoxImage.Error);
            }
        }

        private (string role, string fullName) AuthenticateUser(string login, string password)
        {
            if (string.IsNullOrWhiteSpace(login) || string.IsNullOrWhiteSpace(password))
            {
                return ("guest", null);
            }

            using (var context = new ShoeStoreDBEntities())
            {
                try
                {
                    // ВНИМАНИЕ: В продакшене пароли должны храниться в хешированном виде
                    // и здесь должно происходить сравнение хешей, а не прямых значений
                    var user = context.Users
                        .Include(u => u.Roles)
                        .FirstOrDefault(u => u.Login == login && u.IsActive);

                    if (user != null)
                    {
                        // Хэшируем введенный пароль и сравниваем с хэшем из базы данных
                        byte[] inputPasswordHash = HashPassword(password);
                        
                        // Сравниваем хэши побайтово
                        if (user.PasswordHash != null && CompareByteArrays(user.PasswordHash, inputPasswordHash))
                        {
                            string role = user.Roles?.RoleName ?? "client";
                            string fullName = $"{user.FirstName ?? ""} {user.LastName ?? ""} {user.MiddleName ?? ""}".Trim();
                            if (string.IsNullOrEmpty(fullName))
                                fullName = "Пользователь";

                            return (role, fullName);
                        }
                    }
                    
                    return ("guest", null);
                }
                catch (System.Data.SqlClient.SqlException sqlEx)
                {
                    // Ошибки подключения к БД
                    System.Diagnostics.Debug.WriteLine($"Ошибка подключения к базе данных: {sqlEx.Message}");
                    MessageBox.Show("Ошибка подключения к базе данных. Проверьте подключение к SQL Server.",
                        "Ошибка подключения", MessageBoxButton.OK, MessageBoxImage.Error);
                    return ("guest", null);
                }
                catch (Exception ex)
                {
                    // Логируем ошибку, но не раскрываем детали пользователю
                    System.Diagnostics.Debug.WriteLine($"Ошибка аутентификации: {ex.Message}");
                    return ("guest", null);
                }
            }
        }

        /// <summary>
        /// Хэширует пароль с использованием SHA256
        /// </summary>
        private byte[] HashPassword(string password)
        {
            if (string.IsNullOrEmpty(password))
                return new byte[0];

            using (SHA256 sha256Hash = SHA256.Create())
            {
                // Вычисляем хэш из строки пароля
                byte[] bytes = sha256Hash.ComputeHash(Encoding.UTF8.GetBytes(password));
                return bytes;
            }
        }

        /// <summary>
        /// Сравнивает два массива байтов побайтово (защита от timing attacks)
        /// </summary>
        private bool CompareByteArrays(byte[] array1, byte[] array2)
        {
            if (array1 == null || array2 == null)
                return false;

            if (array1.Length != array2.Length)
                return false;

            bool areEqual = true;
            for (int i = 0; i < array1.Length; i++)
            {
                areEqual &= (array1[i] == array2[i]);
            }

            return areEqual;
        }
    }
}   