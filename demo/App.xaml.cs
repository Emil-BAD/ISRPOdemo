using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Data.Entity.Infrastructure;
using System.Data.SqlClient;
using demo;

namespace demo
{
    /// <summary>
    /// Логика взаимодействия для App.xaml
    /// </summary>
    public partial class App : Application
    {
        protected override void OnStartup(StartupEventArgs e)
        {
            base.OnStartup(e);

            // Проверяем подключение к базе данных при запуске
            if (!TestDatabaseConnection())
            {
                MessageBox.Show(
                    "Не удалось подключиться к базе данных.\n" +
                    "Проверьте, что SQL Server запущен и база данных ShoeStoreDB существует.\n" +
                    "Приложение будет закрыто.",
                    "Ошибка подключения к базе данных",
                    MessageBoxButton.OK,
                    MessageBoxImage.Error);
                Shutdown();
                return;
            }
        }

        private bool TestDatabaseConnection()
        {
            try
            {
                using (var context = new ShoeStoreDBEntities())
                {
                    // Пытаемся выполнить простой запрос для проверки подключения
                    var test = context.Orders.FirstOrDefault();
                    return true;
                }
            }
            catch (SqlException ex)
            {
                System.Diagnostics.Debug.WriteLine($"Ошибка подключения к SQL Server: {ex.Message}");
                return false;
            }
            catch (System.Data.Entity.Core.EntityException ex)
            {
                System.Diagnostics.Debug.WriteLine($"Ошибка Entity Framework: {ex.Message}");
                return false;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Debug.WriteLine($"Ошибка при проверке подключения: {ex.Message}");
                return false;
            }
        }
    }
}
