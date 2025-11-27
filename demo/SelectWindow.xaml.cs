using demo;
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
using System.Windows.Shapes;

namespace demo{
    /// <summary>
    /// Логика взаимодействия для SelectWindow.xaml
    /// </summary>
    public partial class SelectWindow : Window
    {
        string user_role;
        string user_name;
        public SelectWindow(string user_role = "guest", string name_user = "guest")
        {
            InitializeComponent();
            this.user_role = user_role;
            this.user_name = name_user;
            HelloString.Text = $"{user_name}, выберите таблицу.";

            if (user_role == "Авторизированный клиент") { OrderBtn.IsEnabled = false; }
        }




        private void ProductBtn_Click(object sender, RoutedEventArgs e)
        {
            new ProductsWindow(user_role, user_name).Show();
            this.Close();
        }

        private void ExitBtn_Click(object sender, RoutedEventArgs e)
        {
            new MainWindow().Show();
            this.Close();
        }

        private void OrderBtn_Click(object sender, RoutedEventArgs e)
        {
            new OrderWindow(user_role, user_name).Show();
            this.Close();
        }
    }
}
