# Definicja zmiennych i listy usług do sprawdzenia (Tablica)
$ServicesToCheck = @("Spooler", "W32Time", "WinRM", "Dhcp")
$ReportPath = ".\HealthReport_$(Get-Date -Format 'yyyyMMdd').txt"
$Results = @()

Write-Output "Rozpoczynam sprawdzanie stanu serwera..."

# Pętla przechodząca przez każdą usługę z listy
foreach ($ServiceName in $ServicesToCheck) {
    try {
        # Próba pobrania statusu usługi z obsługą błędów (-ErrorAction Stop)
        $Service = Get-Service -Name $ServiceName -ErrorAction Stop
        
        if ($Service.Status -eq "Running") {
            $StatusMessage = "[OK] Usługa $ServiceName działa poprawnie."
        } else {
            $StatusMessage = "[OSTRZEŻENIE] Usługa $ServiceName jest zatrzymana (Status: $($Service.Status))."
        }
    }
    catch {
        # Ten blok wykona się, jeśli usługa nie istnieje na komputerze
        $StatusMessage = "[BŁĄD] Nie znaleziono usługi $ServiceName w systemie."
    }
    
    $Results += $StatusMessage
}



# Sprawdzenie wolnego miejsca na dysku C:
$Disk = Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DeviceID='C:'"
$FreeSpaceGB = [math]::Round($Disk.FreeSpace / 1GB, 2)
$Results += "Wolne miejsce na dysku C: $FreeSpaceGB GB"

# Zapisanie wyników do pliku i wyświetlenie w konsoli
$Results | Out-File -FilePath $ReportPath -Encoding UTF8
$Results