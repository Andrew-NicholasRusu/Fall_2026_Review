using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;
using System.Windows;
using VehicleServiceManager.Models;

namespace VehicleServiceManager;

public partial class MainWindow : Window
{
    private readonly List<ServiceRequest> _serviceRequests = new();

    // This code-behind property is shown in the welcome line through WPF data binding.
    public string WelcomeMessage { get; } = "Welcome to the service desk";

    public MainWindow()
    {
        InitializeComponent();
        DataContext = this;
        UpdateRequestStatus();
    }

    private void RequestStatusCheck_Changed(object sender, RoutedEventArgs e)
    {
        UpdateRequestStatus();
    }

    private void UpdateRequestStatus()
    {
        bool? status = RequestStatusCheck.IsChecked;
        bool additionalServicesEnabled = status != false;

        OilChangeCheck.IsEnabled = additionalServicesEnabled;
        TireRotationCheck.IsEnabled = additionalServicesEnabled;
        BrakeInspectionCheck.IsEnabled = additionalServicesEnabled;
        SubmitRequestButton.IsEnabled = status == true;

        RequestStatusText.Text = status switch
        {
            false => "Not Started — additional services are disabled; submission is unavailable.",
            null => "In Progress — additional services are enabled; submission is unavailable.",
            true => "Ready to Submit — additional services are enabled; submission is available after validation.",
        };
    }

    private void CalculateCostButton_Click(object sender, RoutedEventArgs e)
    {
        ServiceRequest request = CreateCurrentRequest();
        decimal total = request.CalculateTotal();
        CurrentTotalText.Text = $"Current total: {total:C}";

        string services = request.SelectedAdditionalServices.Count == 0
            ? "No additional services"
            : string.Join(", ", request.SelectedAdditionalServices);
        CurrentRequestSummary.Text =
            $"Package: {request.SelectedMaintenancePackage}\nAdditional services: {services}";

        MessageBox.Show(this, $"The current service request totals {total:C}.",
            "Cost calculated", MessageBoxButton.OK, MessageBoxImage.Information);
    }

    private void SubmitRequestButton_Click(object sender, RoutedEventArgs e)
    {
        if (RequestStatusCheck.IsChecked != true)
        {
            ShowValidationError("Set the request status to Ready to Submit before submitting.");
            return;
        }

        if (!TryValidateCustomerAndVehicle(out string validationMessage))
        {
            ShowValidationError(validationMessage);
            return;
        }

        ServiceRequest request = CreateCurrentRequest();
        request.CalculateTotal();

        MessageBoxResult answer = MessageBox.Show(this,
            $"Register this service request for {request.CustomerName}?\n\n" +
            $"Vehicle: {request.VehicleMakeModel} ({request.ManufacturingYear})\n" +
            $"Package: {request.SelectedMaintenancePackage}\nTotal: {request.TotalCost:C}",
            "Confirm service request", MessageBoxButton.YesNo, MessageBoxImage.Question,
            MessageBoxResult.No);

        if (answer != MessageBoxResult.Yes)
        {
            return;
        }

        _serviceRequests.Add(request);
        RefreshRequestsList();
        CurrentTotalText.Text = $"Current total: {request.TotalCost:C}";
        MessageBox.Show(this, "The service request was registered successfully.",
            "Request registered", MessageBoxButton.OK, MessageBoxImage.Information);
    }

    private void ViewRequestsButton_Click(object sender, RoutedEventArgs e)
    {
        RefreshRequestsList();
        MessageBox.Show(this, $"Displayed {_serviceRequests.Count} registered service request(s).",
            "Requests refreshed", MessageBoxButton.OK, MessageBoxImage.Information);
    }

    private void CalculateRevenueButton_Click(object sender, RoutedEventArgs e)
    {
        decimal revenue = CalculateRegisteredRevenue();
        RevenueText.Text = $"Combined request value: {revenue:C}";
        MessageBox.Show(this,
            $"There are {_serviceRequests.Count} registered request(s), with combined revenue of {revenue:C}.",
            "Revenue calculated", MessageBoxButton.OK, MessageBoxImage.Information);
    }

    private void ClearFormButton_Click(object sender, RoutedEventArgs e)
    {
        CustomerNameInput.Clear();
        PhoneNumberInput.Clear();
        VehicleInput.Clear();
        ManufacturingYearInput.Clear();
        BasicPackageRadio.IsChecked = true;
        StandardPackageRadio.IsChecked = false;
        PremiumPackageRadio.IsChecked = false;
        OilChangeCheck.IsChecked = false;
        TireRotationCheck.IsChecked = false;
        BrakeInspectionCheck.IsChecked = false;
        RequestStatusCheck.IsChecked = false;
        CurrentRequestSummary.Text = "Choose a package and services, then calculate the cost.";
        CurrentTotalText.Text = "Current total: $0.00";
        UpdateRequestStatus();
    }

    private ServiceRequest CreateCurrentRequest()
    {
        int.TryParse(ManufacturingYearInput.Text.Trim(), out int year);
        return new ServiceRequest
        {
            CustomerName = CustomerNameInput.Text.Trim(),
            PhoneNumber = PhoneNumberInput.Text.Trim(),
            VehicleMakeModel = VehicleInput.Text.Trim(),
            ManufacturingYear = year,
            SelectedMaintenancePackage = GetSelectedPackage(),
            SelectedAdditionalServices = GetSelectedAdditionalServices()
        };
    }

    private string GetSelectedPackage()
    {
        if (PremiumPackageRadio.IsChecked == true)
        {
            return "Premium Maintenance";
        }

        return StandardPackageRadio.IsChecked == true
            ? "Standard Maintenance"
            : "Basic Inspection";
    }

    private List<string> GetSelectedAdditionalServices()
    {
        var selectedServices = new List<string>();
        if (OilChangeCheck.IsChecked == true) selectedServices.Add("Oil Change");
        if (TireRotationCheck.IsChecked == true) selectedServices.Add("Tire Rotation");
        if (BrakeInspectionCheck.IsChecked == true) selectedServices.Add("Brake Inspection");
        return selectedServices;
    }

    private bool TryValidateCustomerAndVehicle(out string message)
    {
        if (string.IsNullOrWhiteSpace(CustomerNameInput.Text))
        {
            message = "Enter the customer's name.";
            return false;
        }

        string phone = PhoneNumberInput.Text.Trim();
        int phoneDigits = Regex.Matches(phone, @"\d").Count;
        if (phoneDigits is < 7 or > 15 || !Regex.IsMatch(phone, @"^[\d\s()+.-]+$"))
        {
            message = "Enter a valid phone number containing 7 to 15 digits.";
            return false;
        }

        if (string.IsNullOrWhiteSpace(VehicleInput.Text))
        {
            message = "Enter the vehicle make and model.";
            return false;
        }

        if (!int.TryParse(ManufacturingYearInput.Text.Trim(), out int year) ||
            year < 1886 || year > DateTime.Now.Year + 1)
        {
            message = $"Enter a valid manufacturing year from 1886 to {DateTime.Now.Year + 1}.";
            return false;
        }

        message = string.Empty;
        return true;
    }

    // Loop for displaying requests
    private void RefreshRequestsList()
    {
        RequestsListBox.Items.Clear();
        foreach (ServiceRequest request in _serviceRequests)
        {
            RequestsListBox.Items.Add(request);
        }

        RequestCountText.Text = $"Requests: {_serviceRequests.Count}";
        RevenueText.Text = $"Combined request value: {CalculateRegisteredRevenue():C}";
    }

    // Loop for calculating the revenue
    private decimal CalculateRegisteredRevenue()
    {
        decimal totalRevenue = 0;
        foreach (ServiceRequest request in _serviceRequests)
        {
            totalRevenue += request.TotalCost;
        }

        return totalRevenue;
    }

    private void ShowValidationError(string message)
    {
        MessageBox.Show(this, message, "Check request details",
            MessageBoxButton.OK, MessageBoxImage.Warning);
    }
}
