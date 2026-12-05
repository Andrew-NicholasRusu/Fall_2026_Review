using System;
using System.Collections.Generic;
using System.Linq;

namespace VehicleServiceManager.Models;

/// <summary>Represents one vehicle service request submitted by a customer.</summary>
public class ServiceRequest
{
    private static readonly IReadOnlyDictionary<string, decimal> PackagePrices =
        new Dictionary<string, decimal>(StringComparer.OrdinalIgnoreCase)
        {
            ["Basic Inspection"] = 50m,
            ["Standard Maintenance"] = 120m,
            ["Premium Maintenance"] = 200m
        };

    private static readonly IReadOnlyDictionary<string, decimal> AdditionalServicePrices =
        new Dictionary<string, decimal>(StringComparer.OrdinalIgnoreCase)
        {
            ["Oil Change"] = 60m,
            ["Tire Rotation"] = 40m,
            ["Brake Inspection"] = 35m
        };

    public string CustomerName { get; set; } = string.Empty;
    public string PhoneNumber { get; set; } = string.Empty;
    public string VehicleMakeModel { get; set; } = string.Empty;
    public int ManufacturingYear { get; set; }
    public string SelectedMaintenancePackage { get; set; } = "Basic Inspection";
    public List<string> SelectedAdditionalServices { get; set; } = new();
    public decimal TotalCost { get; private set; }

    /// <summary>Recalculates and returns the package price plus selected extra services.</summary>
    public decimal CalculateTotal()
    {
        if (!PackagePrices.TryGetValue(SelectedMaintenancePackage, out decimal packagePrice))
        {
            throw new InvalidOperationException($"Unknown maintenance package: {SelectedMaintenancePackage}");
        }

        TotalCost = packagePrice + SelectedAdditionalServices.Sum(service =>
        {
            if (!AdditionalServicePrices.TryGetValue(service, out decimal price))
            {
                throw new InvalidOperationException($"Unknown additional service: {service}");
            }

            return price;
        });

        return TotalCost;
    }

    public override string ToString() =>
        $"{CustomerName} | {VehicleMakeModel} ({ManufacturingYear}) | " +
        $"{SelectedMaintenancePackage} | {TotalCost:C}";
}
