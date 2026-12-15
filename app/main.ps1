param(
    [string]$Mode = 'Local',
    [string]$BaseDir = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'

# Ensure UTF-8 console output when visible
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$ConfigPath = Join-Path $BaseDir 'config.json'
if (-not (Test-Path -LiteralPath $ConfigPath)) {
    [System.Windows.MessageBox]::Show("ไม่พบไฟล์ config.json ที่ $ConfigPath", "iHC WinTools", 'OK', 'Error') | Out-Null
    exit 1
}

$Config = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json

[string]$XAML = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="iHC WinTools"
        Width="960" Height="680" MinWidth="860" MinHeight="600"
        WindowStartupLocation="CenterScreen"
        Background="#F3F3F3"
        Foreground="#1A1A1A"
        FontFamily="Segoe UI, Leelawadee UI"
        FontSize="13">
    <Window.Resources>
        <Style x:Key="CardStyle" TargetType="Border">
            <Setter Property="Background" Value="#FFFFFF"/>
            <Setter Property="BorderBrush" Value="#E2E2E2"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="CornerRadius" Value="6"/>
            <Setter Property="Padding" Value="16"/>
            <Setter Property="Margin" Value="0,0,0,12"/>
        </Style>

        <Style x:Key="PrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="#0067C0"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="Padding" Value="14,8"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#005A9E"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#004578"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="SecondaryBtn" TargetType="Button">
            <Setter Property="Background" Value="#FFFFFF"/>
            <Setter Property="Foreground" Value="#1A1A1A"/>
            <Setter Property="BorderBrush" Value="#D0D0D0"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="13,7"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#F5F5F5"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#EAEAEA"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="DangerBtn" TargetType="Button">
            <Setter Property="Background" Value="#FFFFFF"/>
            <Setter Property="Foreground" Value="#B42318"/>
            <Setter Property="BorderBrush" Value="#E6B8B5"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="12,7"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#FEF3F2"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="NavBtn" TargetType="Button">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="#333333"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="HorizontalContentAlignment" Value="Left"/>
            <Setter Property="Padding" Value="14,10"/>
            <Setter Property="Margin" Value="0,2"/>
            <Setter Property="FontSize" Value="13.5"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" CornerRadius="5" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Left" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="#EAEAEA"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="CheckBox">
            <Setter Property="Margin" Value="0,5"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
        </Style>
    </Window.Resources>

    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="62"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="145"/>
        </Grid.RowDefinitions>

        <!-- Top Header -->
        <Border Grid.Row="0" Background="#FFFFFF" BorderBrush="#E2E2E2" BorderThickness="0,0,0,1" Padding="20,10">
            <DockPanel LastChildFill="False">
                <StackPanel DockPanel.Dock="Left" VerticalAlignment="Center">
                    <TextBlock x:Name="TxtAppTitle" Text="iHC WinTools" FontSize="18" FontWeight="Bold" Foreground="#1A1A1A"/>
                    <TextBlock Text="ชุดเครื่องมือตั้งค่า ตรวจเช็ก และดูแล Windows 10 / 11" FontSize="12" Foreground="#5F6368"/>
                </StackPanel>
                <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                    <Border Background="#EBF3FC" BorderBrush="#C5DDF7" BorderThickness="1" CornerRadius="4" Padding="8,3" Margin="0,0,8,0">
                        <TextBlock x:Name="TxtVersionBadge" Text="v1.0.0" FontSize="11.5" FontWeight="SemiBold" Foreground="#0067C0"/>
                    </Border>
                    <Border Background="#F3F3F3" BorderBrush="#DCDCDC" BorderThickness="1" CornerRadius="4" Padding="8,3">
                        <TextBlock x:Name="TxtModeBadge" Text="Local" FontSize="11.5" Foreground="#444444"/>
                    </Border>
                </StackPanel>
            </DockPanel>
        </Border>

        <!-- Main Body -->
        <Grid Grid.Row="1">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="225"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>

            <!-- Left Sidebar -->
            <Border Grid.Column="0" Background="#F9F9F9" BorderBrush="#E2E2E2" BorderThickness="0,0,1,0" Padding="12,14">
                <DockPanel LastChildFill="True">
                    <StackPanel DockPanel.Dock="Bottom">
                        <Separator Margin="0,8,0,10" Background="#E2E2E2"/>
                        <Button x:Name="BtnRevertAll" Content="คืนค่าเริ่มต้น Windows" Style="{StaticResource DangerBtn}" Margin="0,0,0,10"/>
                        <TextBlock x:Name="TxtCredit" Text="powered by Toei.iHC" FontSize="11.5" Foreground="#6B7280" HorizontalAlignment="Center"/>
                    </StackPanel>

                    <StackPanel DockPanel.Dock="Top">
                        <TextBlock Text="หมวดเครื่องมือ" FontSize="11.5" FontWeight="SemiBold" Foreground="#6B7280" Margin="12,0,0,6"/>
                        <Button x:Name="NavSetup" Content="ตั้งค่าหลังลง Windows" Style="{StaticResource NavBtn}"/>
                        <Button x:Name="NavDriver" Content="ไดรเวอร์ &amp; ปรับไฟ RGB" Style="{StaticResource NavBtn}"/>
                        <Button x:Name="NavFreeze" Content="แก้ค้าง &amp; เสียงช็อต" Style="{StaticResource NavBtn}"/>
                        <Button x:Name="NavHealth" Content="เช็กสเปก &amp; เทสต์เครื่อง" Style="{StaticResource NavBtn}"/>
                    </StackPanel>
                </DockPanel>
            </Border>

            <!-- Right Content Panels -->
            <Grid Grid.Column="1" Margin="18,14,18,8">
                <!-- Panel 1: Post-Install Setup -->
                <ScrollViewer x:Name="PanelSetup" VerticalScrollBarVisibility="Auto">
                    <StackPanel>
                        <TextBlock Text="ตั้งค่าหลังลง Windows 10 / 11" FontSize="16" FontWeight="SemiBold" Margin="0,0,0,10"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="รายการตั้งค่าระบบ (แนะนำให้ติ๊กครบแล้วกดเริ่ม)" FontWeight="SemiBold" Margin="0,0,0,8"/>
                                <CheckBox x:Name="ChkLang" IsChecked="True" Content="ภาษาไทย/EN + ปุ่มตัวหนอน (~) + เวลาไทย UTC+7 + Region ไทย (พ.ศ.) + Non-Unicode ไทย"/>
                                <CheckBox x:Name="ChkDesktop" IsChecked="True" Content="โชว์ไอคอน 4 ตัว (This PC, ถังขยะ, Control Panel, User's Files) + นามสกุลไฟล์ + เปิด This PC"/>
                                <CheckBox x:Name="ChkPerf" IsChecked="True" Content="High Performance + ปิดพักไฟ USB/PCIe + ปิด Fast Startup/MPO + ปิด Mouse Accel + ปิดโฆษณา/Widget/Startup OneDrive"/>
                                <CheckBox x:Name="ChkUAC" IsChecked="True" Content="ปิดหน้าต่างถาม UAC เป็น Never notify (คง EnableLUA=1 ให้แอป Store ใช้งานได้)"/>
                                <TextBlock Text="หมายเหตุ: การปิด UAC เหมาะกับเครื่องที่ดูแลเอง และควรรีสตาร์ทเครื่อง 1 ครั้งหลังตั้งค่าเสร็จ" FontSize="11.5" Foreground="#6B7280" Margin="22,2,0,10"/>
                                <StackPanel Orientation="Horizontal">
                                    <Button x:Name="BtnApplySetup" Content="เริ่มตั้งค่าตามที่เลือก" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,0"/>
                                    <Button x:Name="BtnRestartExplorer" Content="รีสตาร์ท Explorer" Style="{StaticResource SecondaryBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8">
                                    <TextBlock Text="ติดตั้งโปรแกรมพื้นฐานผ่าน Winget (ต้องต่อเน็ต)" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                    <StackPanel Orientation="Horizontal" DockPanel.Dock="Right" HorizontalAlignment="Right">
                                        <Button x:Name="BtnAppsAll" Content="เลือกทั้งหมด" Style="{StaticResource SecondaryBtn}" Padding="10,4" Margin="0,0,6,0"/>
                                        <Button x:Name="BtnAppsNone" Content="ไม่เลือก" Style="{StaticResource SecondaryBtn}" Padding="10,4"/>
                                    </StackPanel>
                                </DockPanel>
                                <UniformGrid x:Name="PanelBasicApps" Columns="2" Margin="0,0,0,10"/>
                                <Button x:Name="BtnInstallApps" Content="ติดตั้งโปรแกรมที่เลือก (Winget)" Style="{StaticResource PrimaryBtn}" HorizontalAlignment="Left"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 2: Drivers & RGB -->
                <ScrollViewer x:Name="PanelDriver" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="จัดการไดรเวอร์ &amp; ซอฟต์แวร์ปรับไฟ RGB" FontSize="16" FontWeight="SemiBold" Margin="0,0,0,10"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ไดรเวอร์มาตรฐาน (ปลอดภัย ไม่ชน Windows Update)" FontWeight="SemiBold" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2" Margin="0,0,0,6">
                                    <Button x:Name="BtnScanHW" Content="1. เช็กฮาร์ดแวร์ &amp; ไดรเวอร์ที่ขาด" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"/>
                                    <Button x:Name="BtnWuDrivers" Content="2. ดึงไดรเวอร์ผ่าน Windows Update" Style="{StaticResource PrimaryBtn}" Margin="0,0,0,8"/>
                                    <Button x:Name="BtnAutoVendor" Content="3. เปิด/ลงตัวอัปเดตค่ายแท้ (NV/AMD/Intel)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"/>
                                    <Button x:Name="BtnBackupDrv" Content="แบ็กอัปไดรเวอร์ลง Desktop" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"/>
                                    <Button x:Name="BtnLockWu" Content="4. ล็อกกัน WU ทับไดรเวอร์" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"/>
                                    <Button x:Name="BtnUnlockWu" Content="5. ปลดล็อก WU (คืนค่าเดิม)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"/>
                                    <Button x:Name="BtnInstSdio" Content="ลง SDIO (Snappy Driver Origin)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"/>
                                    <Button x:Name="BtnInstDdu" Content="ลง DDU (ล้างไดรเวอร์การ์ดจอ)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ปรับไฟ RGB &amp; ซอฟต์แวร์เมนบอร์ด / การ์ดจอสะอาด" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <Border Background="#FFF8EB" BorderBrush="#F2D9A6" BorderThickness="1" CornerRadius="4" Padding="10,7" Margin="0,0,0,10">
                                    <TextBlock Text="คำแนะนำ: ควรเลือกใช้โปรแกรมปรับไฟ RGB เพียงตัวเดียว ห้ามลงหลายค่ายซ้อนกันเพราะอาจแย่งคุม RAM จนเครื่องค้างหรือเสียงช็อต" FontSize="12" Foreground="#7A4F01" TextWrapping="Wrap"/>
                                </Border>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnOpenRgb" Content="ติดตั้ง OpenRGB (แนะนำ - เบา)" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"/>
                                    <Button x:Name="BtnSignalRgb" Content="ติดตั้ง SignalRGB (เอฟเฟกต์ครบ)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"/>
                                    <Button x:Name="BtnNvClean" Content="ติดตั้ง NVCleanstall (ไดรเวอร์ NV สะอาด)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"/>
                                    <Button x:Name="BtnMbSoftware" Content="ตรวจเมนบอร์ด &amp; เปิดเว็บค่ายแท้" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 3: Freeze & Audio Fix -->
                <ScrollViewer x:Name="PanelFreeze" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="แก้ปัญหาคอมค้าง กระตุก และเสียงช็อต" FontSize="16" FontWeight="SemiBold" Margin="0,0,0,10"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ชุดแก้ปัญหาซอฟต์แวร์ที่พบบ่อย" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <TextBlock TextWrapping="Wrap" Foreground="#444444" Margin="0,0,0,12">
                                    - ปิดโหมดประหยัดไฟ USB Selective Suspend, PCIe ASPM และ Hard Disk Sleep&#x0a;- ปิด Fast Startup และ Windows MPO (ลดอาการค้างสั้นๆ และเสียงช็อต)&#x0a;- ล้างค่า BCD Clock กลับค่ามาตรฐาน Windows และรีสตาร์ทบริการเสียง&#x0a;- ซ่อมไฟล์ระบบ Windows ด้วย DISM + SFC และบันทึก Log อาการไว้ที่ Desktop\PC_Freeze_Diag.txt
                                </TextBlock>
                                <StackPanel Orientation="Horizontal" Margin="0,0,0,8">
                                    <Button x:Name="BtnFreezeFull" Content="รันชุดแก้ค้าง + ซ่อม Windows (DISM/SFC) + เก็บ Log" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,0"/>
                                </StackPanel>
                                <StackPanel Orientation="Horizontal">
                                    <Button x:Name="BtnFreezeQuick" Content="แก้เฉพาะตั้งค่า + รีสตาร์ทเสียง (ไว 5 วิ)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"/>
                                    <Button x:Name="BtnFreezeDiag" Content="เก็บ Log วินิจฉัยอย่างเดียว" Style="{StaticResource SecondaryBtn}"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 4: Health & Stress Test -->
                <ScrollViewer x:Name="PanelHealth" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="เช็กสเปกเครื่อง สุขภาพอุปกรณ์ &amp; เทสต์ความเสถียร" FontSize="16" FontWeight="SemiBold" Margin="0,0,0,10"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ตรวจเช็กสเปกและทดสอบอัตโนมัติ" FontWeight="SemiBold" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnHealthReport" Content="สร้างรายงานสเปก + สุขภาพ SSD + Error" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"/>
                                    <Button x:Name="BtnQuickBench" Content="Quick Auto-Test (CPU / RAM / Disk 1-2 นาที)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"/>
                                    <Button x:Name="BtnChkdsk" Content="สแกนดิสก์ C: ออนไลน์ (chkdsk /scan)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"/>
                                    <Button x:Name="BtnMdsched" Content="เปิดตัวเช็ก RAM ของ Windows (mdsched)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,8">
                                    <TextBlock Text="ติดตั้งโปรแกรม Stress Test ระดับช่าง (Winget)" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                    <Button x:Name="BtnStressAll" Content="ติดตั้งครบทั้ง 5 ตัว" Style="{StaticResource PrimaryBtn}" DockPanel.Dock="Right" HorizontalAlignment="Right" Padding="12,5"/>
                                </DockPanel>
                                <UniformGrid x:Name="PanelStressTools" Columns="2"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </Grid>
        </Grid>

        <!-- Bottom Activity Log -->
        <Border Grid.Row="2" Background="#FFFFFF" BorderBrush="#E2E2E2" BorderThickness="0,1,0,0" Padding="14,8">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                </Grid.RowDefinitions>
                <DockPanel Grid.Row="0" Margin="0,0,0,4">
                    <TextBlock Text="บันทึกการทำงาน (Activity Log)" FontSize="12" FontWeight="SemiBold" Foreground="#444444" VerticalAlignment="Center"/>
                    <Button x:Name="BtnClearLog" Content="ล้าง Log" Style="{StaticResource SecondaryBtn}" DockPanel.Dock="Right" HorizontalAlignment="Right" Padding="10,2" FontSize="11.5"/>
                </DockPanel>
                <TextBox x:Name="TxtLog" Grid.Row="1" IsReadOnly="True" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto" TextWrapping="Wrap" Background="#FAFAFA" BorderBrush="#E2E2E2" FontFamily="Consolas, Segoe UI" FontSize="12" Padding="8,5"/>
            </Grid>
        </Border>
    </Grid>
</Window>
'@

$Window = [Windows.Markup.XamlReader]::Parse($XAML)

# Locate controls
$TxtAppTitle = $Window.FindName('TxtAppTitle')
$TxtVersionBadge = $Window.FindName('TxtVersionBadge')
$TxtModeBadge = $Window.FindName('TxtModeBadge')
$TxtCredit = $Window.FindName('TxtCredit')
$TxtLog = $Window.FindName('TxtLog')

$NavSetup = $Window.FindName('NavSetup')
$NavDriver = $Window.FindName('NavDriver')
$NavFreeze = $Window.FindName('NavFreeze')
$NavHealth = $Window.FindName('NavHealth')

$PanelSetup = $Window.FindName('PanelSetup')
$PanelDriver = $Window.FindName('PanelDriver')
$PanelFreeze = $Window.FindName('PanelFreeze')
$PanelHealth = $Window.FindName('PanelHealth')

$TxtAppTitle.Text = $Config.appName
$Window.Title = $Config.appName
$TxtVersionBadge.Text = "v$($Config.version)"
$TxtModeBadge.Text = $Mode
$TxtCredit.Text = $Config.credit

function Write-AppLog {
    param([string]$Message)
    $ts = (Get-Date).ToString('HH:mm:ss')
    $TxtLog.AppendText("[$ts] $Message`r`n")
    $TxtLog.ScrollToEnd()
}

function Start-ConsoleTask {
    param(
        [string]$Title,
        [string]$ScriptBody
    )
    $taskPath = Join-Path $env:TEMP 'iHC_WinTools_task.ps1'
    $header = "`$Host.UI.RawUI.WindowTitle = '$($Title.Replace("'", "''"))'`r`n[Console]::OutputEncoding = [System.Text.Encoding]::UTF8`r`n"
    $footer = "`r`nWrite-Host ''`r`nWrite-Host '=== เสร็จสิ้น! สามารถปิดหน้าต่างนี้ได้ ===' -ForegroundColor Green"
    $utf8Bom = New-Object System.Text.UTF8Encoding($true)
    [System.IO.File]::WriteAllText($taskPath, ($header + $ScriptBody + $footer), $utf8Bom)
    Start-Process -FilePath 'powershell.exe' -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-NoExit', '-File', $taskPath
}

function Test-WingetAvailable {
    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
        [System.Windows.MessageBox]::Show("ไม่พบคำสั่ง winget ในเครื่อง กรุณาต่อเน็ตแล้วอัปเดต 'App Installer' ใน Microsoft Store ก่อน", $Config.appName, 'OK', 'Warning') | Out-Null
        Write-AppLog "ไม่พบคำสั่ง winget ในเครื่อง"
        return $false
    }
    return $true
}

function Install-WingetPackageBatch {
    param(
        [string]$Title,
        [array]$Packages
    )
    if (-not (Test-WingetAvailable)) { return }
    if ($Packages.Count -eq 0) {
        [System.Windows.MessageBox]::Show("กรุณาเลือกอย่างน้อย 1 โปรแกรม", $Config.appName, 'OK', 'Information') | Out-Null
        return
    }
    $lines = @()
    foreach ($p in $Packages) {
        $src = if ($p.source) { $p.source } else { 'winget' }
        $lines += "Write-Host '[Winget] Installing $($p.name)...' -ForegroundColor Cyan"
        $lines += "winget install --exact --id '$($p.id)' --source '$src' --accept-package-agreements --accept-source-agreements --silent"
    }
    Write-AppLog "เปิดหน้าต่างติดตั้ง Winget: $Title ($($Packages.Count) รายการ)"
    Start-ConsoleTask -Title $Title -ScriptBody ($lines -join "`r`n")
}

function Set-ActiveNav {
    param([string]$TabName)
    $navMap = @{
        Setup  = @{ Btn = $NavSetup;  Panel = $PanelSetup }
        Driver = @{ Btn = $NavDriver; Panel = $PanelDriver }
        Freeze = @{ Btn = $NavFreeze; Panel = $PanelFreeze }
        Health = @{ Btn = $NavHealth; Panel = $PanelHealth }
    }
    foreach ($key in $navMap.Keys) {
        $item = $navMap[$key]
        if ($key -eq $TabName) {
            $item.Panel.Visibility = 'Visible'
            $item.Btn.Background = '#EBF3FC'
            $item.Btn.Foreground = '#0067C0'
            $item.Btn.FontWeight = 'SemiBold'
        } else {
            $item.Panel.Visibility = 'Collapsed'
            $item.Btn.Background = 'Transparent'
            $item.Btn.Foreground = '#333333'
            $item.Btn.FontWeight = 'Normal'
        }
    }
}

$NavSetup.Add_Click({ Set-ActiveNav 'Setup' })
$NavDriver.Add_Click({ Set-ActiveNav 'Driver' })
$NavFreeze.Add_Click({ Set-ActiveNav 'Freeze' })
$NavHealth.Add_Click({ Set-ActiveNav 'Health' })
Set-ActiveNav 'Setup'

$Window.FindName('BtnClearLog').Add_Click({ $TxtLog.Clear() })

# Populate Basic Apps Checkboxes from config.json
$PanelBasicApps = $Window.FindName('PanelBasicApps')
$AppCheckBoxes = @()
foreach ($app in $Config.basicApps) {
    $cb = New-Object System.Windows.Controls.CheckBox
    $cb.Content = "$($app.name) [$($app.category)]"
    $cb.IsChecked = [bool]$app.defaultChecked
    $cb.Tag = $app
    $cb.Margin = '0,3,10,3'
    $null = $PanelBasicApps.Children.Add($cb)
    $AppCheckBoxes += $cb
}

$Window.FindName('BtnAppsAll').Add_Click({
    foreach ($cb in $AppCheckBoxes) { $cb.IsChecked = $true }
})
$Window.FindName('BtnAppsNone').Add_Click({
    foreach ($cb in $AppCheckBoxes) { $cb.IsChecked = $false }
})
$Window.FindName('BtnInstallApps').Add_Click({
    $selected = @($AppCheckBoxes | Where-Object { $_.IsChecked } | ForEach-Object { $_.Tag })
    Install-WingetPackageBatch -Title 'iHC WinTools - Install Basic Apps' -Packages $selected
})

# Populate Stress Tools Buttons from config.json
$PanelStressTools = $Window.FindName('PanelStressTools')
$stressIdx = 0
foreach ($tool in $Config.stressTools) {
    $btn = New-Object System.Windows.Controls.Button
    $btn.Content = $tool.name
    $btn.Style = $Window.Resources['SecondaryBtn']
    $rightMargin = if ($stressIdx % 2 -eq 0) { 8 } else { 0 }
    $btn.Margin = "0,0,$rightMargin,8"
    $btn.Tag = $tool
    $btn.Add_Click({
        param($sender, $e)
        $t = $sender.Tag
        Install-WingetPackageBatch -Title "Install $($t.name)" -Packages @($t)
    })
    $null = $PanelStressTools.Children.Add($btn)
    $stressIdx++
}

$Window.FindName('BtnStressAll').Add_Click({
    Install-WingetPackageBatch -Title 'iHC WinTools - Install Stress Test Tools' -Packages @($Config.stressTools)
})

# Helper Functions for System Tweaks
function Invoke-RefreshExplorer {
    Write-AppLog "กำลังรีสตาร์ท Explorer..."
    Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Process explorer.exe
}

function Apply-LanguageAndRegion {
    Write-AppLog "ตั้งค่าภาษา EN-US / TH-TH, ปุ่มตัวหนอน (~), เวลาไทย UTC+7 และ Region พ.ศ...."
    $l = Get-WinUserLanguageList
    if (-not ($l | Where-Object LanguageTag -eq 'en-US')) { $l.Add('en-US') }
    if (-not ($l | Where-Object LanguageTag -eq 'th-TH')) { $l.Add('th-TH') }
    Set-WinUserLanguageList $l -Force
    Set-WinHomeLocation -GeoId 227
    Set-Culture th-TH
    Set-WinSystemLocale -SystemLocale th-TH

    $toggle = 'HKCU:\Keyboard Layout\Toggle'
    if (-not (Test-Path $toggle)) { New-Item -Path $toggle -Force | Out-Null }
    Set-ItemProperty -Path $toggle -Name 'Language Hotkey' -Value '4' -Type String
    Set-ItemProperty -Path $toggle -Name 'Hotkey' -Value '4' -Type String
    Set-ItemProperty -Path $toggle -Name 'Layout Hotkey' -Value '3' -Type String

    & tzutil /s "SE Asia Standard Time" | Out-Null
    & net start w32time 2>$null | Out-Null
    & w32tm /resync /force 2>$null | Out-Null
}

function Apply-DesktopAndExplorer {
    Write-AppLog "ตั้งค่าโชว์ไอคอน 4 ตัว, โชว์นามสกุลไฟล์ และเปิด Explorer หน้า This PC..."
    $deskKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel'
    if (-not (Test-Path $deskKey)) { New-Item -Path $deskKey -Force | Out-Null }
    Set-ItemProperty -Path $deskKey -Name '{20D04FE0-3AEA-1069-A2D8-08002B30309D}' -Value 0 -Type DWord
    Set-ItemProperty -Path $deskKey -Name '{645FF040-5081-101B-9F08-00AA002F954E}' -Value 0 -Type DWord
    Set-ItemProperty -Path $deskKey -Name '{5399E694-6CE5-4D6C-8FCE-1D8870FDCBA0}' -Value 0 -Type DWord
    Set-ItemProperty -Path $deskKey -Name '{59031a47-3f72-44a7-89c5-5595fe6b30ee}' -Value 0 -Type DWord
    Set-ItemProperty -Path $deskKey -Name '{F02C1A0D-BE21-4350-88B0-7367FC96EF3C}' -Value 1 -Type DWord

    $advKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
    Set-ItemProperty -Path $advKey -Name 'HideFileExt' -Value 0 -Type DWord
    Set-ItemProperty -Path $advKey -Name 'LaunchTo' -Value 1 -Type DWord
}

function Apply-FreezeAndPowerTweaks {
    param([bool]$FullCleanUi = $true)
    Write-AppLog "ตั้งค่าพลังงาน, ปิด USB/PCIe Sleep, ปิด Fast Startup, ปิด MPO และรีเซ็ต BCD..."
    & powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2>$null | Out-Null
    & powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 2>$null | Out-Null
    & powercfg /setdcvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 2>$null | Out-Null
    & powercfg /setacvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0 2>$null | Out-Null
    & powercfg /setdcvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 0 2>$null | Out-Null
    & powercfg /setacvalueindex SCHEME_CURRENT 0012ee47-9041-4b5d-9b77-535fba8b1442 6738e2c4-e8a5-4a42-b16a-e040e769756e 0 2>$null | Out-Null
    & powercfg /setactive SCHEME_CURRENT 2>$null | Out-Null

    Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name 'HiberbootEnabled' -Value 0 -Type DWord
    $dwmKey = 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm'
    if (-not (Test-Path $dwmKey)) { New-Item -Path $dwmKey -Force | Out-Null }
    Set-ItemProperty -Path $dwmKey -Name 'OverlayTestMode' -Value 5 -Type DWord
    & bcdedit /deletevalue useplatformclock 2>$null | Out-Null
    & bcdedit /deletevalue disabledynamictick 2>$null | Out-Null

    if ($FullCleanUi) {
        Write-AppLog "ปิด Mouse Acceleration, Sticky Keys, โฆษณา Start/Bing, Widget และ Startup OneDrive..."
        Set-ItemProperty -Path 'HKCU:\Control Panel\Mouse' -Name 'MouseSpeed' -Value '0' -Type String
        Set-ItemProperty -Path 'HKCU:\Control Panel\Mouse' -Name 'MouseThreshold1' -Value '0' -Type String
        Set-ItemProperty -Path 'HKCU:\Control Panel\Mouse' -Name 'MouseThreshold2' -Value '0' -Type String
        Set-ItemProperty -Path 'HKCU:\Control Panel\Accessibility\StickyKeys' -Name 'Flags' -Value '506' -Type String

        $gbKey = 'HKCU:\Software\Microsoft\GameBar'
        if (-not (Test-Path $gbKey)) { New-Item -Path $gbKey -Force | Out-Null }
        Set-ItemProperty -Path $gbKey -Name 'AllowAutoGameMode' -Value 1 -Type DWord
        Set-ItemProperty -Path $gbKey -Name 'AutoGameModeEnabled' -Value 1 -Type DWord

        $cdm = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager'
        if (Test-Path $cdm) {
            foreach ($n in @('SubscribedContent-338388Enabled','SubscribedContent-338389Enabled','SubscribedContent-353694Enabled','SubscribedContent-353696Enabled','SystemPaneSuggestionsEnabled','SoftLandingEnabled')) {
                Set-ItemProperty -Path $cdm -Name $n -Value 0 -Type DWord
            }
        }
        $advKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
        Set-ItemProperty -Path $advKey -Name 'Start_IrisRecommendations' -Value 0 -Type DWord
        Set-ItemProperty -Path $advKey -Name 'TaskbarDa' -Value 0 -Type DWord

        $polExp = 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'
        if (-not (Test-Path $polExp)) { New-Item -Path $polExp -Force | Out-Null }
        Set-ItemProperty -Path $polExp -Name 'DisableSearchBoxSuggestions' -Value 1 -Type DWord

        $dsh = 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh'
        if (-not (Test-Path $dsh)) { New-Item -Path $dsh -Force | Out-Null }
        Set-ItemProperty -Path $dsh -Name 'AllowNewsAndInterests' -Value 0 -Type DWord

        Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'OneDrive' -ErrorAction SilentlyContinue
    }
}

function Apply-UacNeverNotify {
    Write-AppLog "ตั้งค่า UAC เป็น Never notify (คง EnableLUA=1)..."
    $uacKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
    Set-ItemProperty -Path $uacKey -Name 'ConsentPromptBehaviorAdmin' -Value 0 -Type DWord
    Set-ItemProperty -Path $uacKey -Name 'PromptOnSecureDesktop' -Value 0 -Type DWord
    Set-ItemProperty -Path $uacKey -Name 'EnableLUA' -Value 1 -Type DWord
}

function Export-FreezeDiagLog {
    $log = Join-Path $env:USERPROFILE 'Desktop\PC_Freeze_Diag.txt'
    Write-AppLog "กำลังรวบรวมข้อมูลวินิจฉัยไปที่ $log ..."
    $sb = New-Object System.Text.StringBuilder
    $null = $sb.AppendLine("=== PC FREEZE & AUDIO DIAGNOSTIC LOG ===")
    $null = $sb.AppendLine("Generated: $(Get-Date)")
    $null = $sb.AppendLine("")
    $null = $sb.AppendLine("=== CPU / BIOS / GPU ===")
    $null = $sb.AppendLine((Get-CimInstance Win32_Processor | Select-Object Name | Format-List | Out-String))
    $null = $sb.AppendLine((Get-CimInstance Win32_BIOS | Select-Object SMBIOSBIOSVersion,ReleaseDate | Format-List | Out-String))
    $null = $sb.AppendLine((Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion | Format-List | Out-String))
    $null = $sb.AppendLine("=== DISK HEALTH ===")
    $null = $sb.AppendLine((Get-PhysicalDisk | Select-Object FriendlyName,MediaType,HealthStatus,OperationalStatus | Format-Table -AutoSize | Out-String))
    $null = $sb.AppendLine("=== RECENT CRITICAL / ERROR SYSTEM EVENTS (TOP 30) ===")
    $null = $sb.AppendLine((Get-WinEvent -FilterHashtable @{LogName='System';Level=1,2} -MaxEvents 30 -ErrorAction SilentlyContinue | Format-List TimeCreated,Id,ProviderName,Message | Out-String))
    $null = $sb.AppendLine("=== FREEZE / HARDWARE / DRIVER WARNINGS (TOP 30) ===")
    $null = $sb.AppendLine((Get-WinEvent -FilterHashtable @{LogName='System';Level=3} -MaxEvents 200 -ErrorAction SilentlyContinue | Where-Object { $_.ProviderName -match 'Display|nvlddmkm|amdkmdag|WHEA|stor|disk|nvme|Audio|USB' } | Select-Object -First 30 TimeCreated,Id,ProviderName,Message | Format-List | Out-String))
    [System.IO.File]::WriteAllText($log, $sb.ToString(), (New-Object System.Text.UTF8Encoding($true)))
    Write-AppLog "บันทึกไฟล์ Log เรียบร้อย: $log"
    return $log
}

# Panel 1 Actions
$Window.FindName('BtnApplySetup').Add_Click({
    try {
        $needExplorer = $false
        if ($Window.FindName('ChkLang').IsChecked) { Apply-LanguageAndRegion }
        if ($Window.FindName('ChkDesktop').IsChecked) { Apply-DesktopAndExplorer; $needExplorer = $true }
        if ($Window.FindName('ChkPerf').IsChecked) { Apply-FreezeAndPowerTweaks -FullCleanUi $true; $needExplorer = $true }
        if ($Window.FindName('ChkUAC').IsChecked) { Apply-UacNeverNotify }
        if ($needExplorer) { Invoke-RefreshExplorer }
        Write-AppLog "ตั้งค่าตามที่เลือกเสร็จสมบูรณ์! กรุณารีสตาร์ทเครื่อง 1 ครั้ง"
        [System.Windows.MessageBox]::Show("ตั้งค่าเรียบร้อยแล้ว! กรุณารีสตาร์ทเครื่อง 1 ครั้งเพื่อให้ภาษา, ปุ่ม ~, UAC และค่าทั้งหมดมีผล", $Config.appName, 'OK', 'Information') | Out-Null
    } catch {
        Write-AppLog "เกิดข้อผิดพลาด: $($_.Exception.Message)"
        [System.Windows.MessageBox]::Show($_.Exception.Message, $Config.appName, 'OK', 'Error') | Out-Null
    }
})

$Window.FindName('BtnRestartExplorer').Add_Click({
    Invoke-RefreshExplorer
})

# Panel 2 Actions
$Window.FindName('BtnScanHW').Add_Click({
    $mb = Get-CimInstance Win32_BaseBoard | Select-Object -First 1
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $gpus = @(Get-CimInstance Win32_VideoController)
    $errDevs = @(Get-CimInstance Win32_PnPEntity | Where-Object { $_.ConfigManagerErrorCode -ne 0 })
    $wuLock = Get-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -Name 'ExcludeWUDriversInQualityUpdate' -ErrorAction SilentlyContinue

    Write-AppLog "=== สเปก & สถานะไดรเวอร์ ==="
    Write-AppLog "Mainboard: $($mb.Manufacturer) $($mb.Product)"
    Write-AppLog "CPU: $($cpu.Name)"
    foreach ($g in $gpus) { Write-AppLog "GPU: $($g.Name) (Driver: $($g.DriverVersion))" }
    if ($errDevs.Count -gt 0) {
        foreach ($d in $errDevs) { Write-AppLog "[ขาดไดรเวอร์/Error $($d.ConfigManagerErrorCode)] $($d.Name)" }
    } else {
        Write-AppLog "Device Manager: อุปกรณ์ครบทุกตัว ไม่มีเครื่องหมายตกใจ"
    }
    if ($wuLock -and $wuLock.ExcludeWUDriversInQualityUpdate -eq 1) {
        Write-AppLog "สถานะล็อก WU: LOCKED (กัน Windows Update ทับไดรเวอร์)"
    } else {
        Write-AppLog "สถานะล็อก WU: UNLOCKED (ค่าเริ่มต้น)"
    }
})

$Window.FindName('BtnWuDrivers').Add_Click({
    $wuLock = Get-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -Name 'ExcludeWUDriversInQualityUpdate' -ErrorAction SilentlyContinue
    if ($wuLock -and $wuLock.ExcludeWUDriversInQualityUpdate -eq 1) {
        [System.Windows.MessageBox]::Show("ตอนนี้เปิด 'ล็อกกัน WU ทับไดรเวอร์' อยู่ กรุณากด 'ปลดล็อก WU' ก่อนค่อยดึงไดรเวอร์", $Config.appName, 'OK', 'Warning') | Out-Null
        Write-AppLog "ติดล็อก WU อยู่ กรุณาปลดล็อกก่อน"
        return
    }
    $script = @'
$q = 'IsInstalled=0 and Type=' + [char]39 + 'Driver' + [char]39 + ' and IsHidden=0'
$s = New-Object -ComObject Microsoft.Update.Session
$searcher = $s.CreateUpdateSearcher()
Write-Host 'Searching Windows Update for WHQL drivers...' -ForegroundColor Cyan
$res = $searcher.Search($q)
$cnt = $res.Updates.Count
if ($cnt -eq 0) { Write-Host 'No new drivers found on Windows Update.' -ForegroundColor Green; exit 0 }
Write-Host ('Found ' + $cnt + ' driver(s):') -ForegroundColor Yellow
$toDl = New-Object -ComObject Microsoft.Update.UpdateColl
foreach ($u in $res.Updates) {
    Write-Host (' - ' + $u.Title)
    if (-not $u.EulaAccepted) { $u.AcceptEula() }
    $null = $toDl.Add($u)
}
Write-Host 'Downloading drivers...' -ForegroundColor Cyan
$dl = $s.CreateUpdateDownloader(); $dl.Updates = $toDl; $dlRes = $dl.Download()
Write-Host ('Download ResultCode: ' + $dlRes.ResultCode)
Write-Host 'Installing drivers...' -ForegroundColor Cyan
$inst = $s.CreateUpdateInstaller(); $inst.Updates = $toDl; $instRes = $inst.Install()
Write-Host ('Install ResultCode: ' + $instRes.ResultCode + ' | RebootRequired: ' + $instRes.RebootRequired) -ForegroundColor Green
'@
    Write-AppLog "เปิดหน้าต่างค้นหาและติดตั้งไดรเวอร์ผ่าน Windows Update..."
    Start-ConsoleTask -Title 'Windows Update Driver Installer' -ScriptBody $script
})

$Window.FindName('BtnAutoVendor').Add_Click({
    $allNames = ((Get-CimInstance Win32_VideoController).Name + (Get-CimInstance Win32_Processor).Name) -join ' '
    $matched = $false
    if ($allNames -match 'NVIDIA') {
        Write-AppLog "ตรวจพบ NVIDIA -> เปิดหน้าดาวน์โหลด NVIDIA App"
        Start-Process $Config.urls.nvidiaApp
        $matched = $true
    }
    if ($allNames -match 'AMD|Radeon|Ryzen') {
        Write-AppLog "ตรวจพบ AMD -> เปิดหน้าดาวน์โหลด AMD Auto-Detect"
        Start-Process $Config.urls.amdDrivers
        $matched = $true
    }
    if ($allNames -match 'Intel') {
        if (Get-Command winget -ErrorAction SilentlyContinue) {
            $pkg = [PSCustomObject]@{ id = $Config.driverTools.intelDsa; source = 'winget'; name = 'Intel Driver & Support Assistant' }
            Install-WingetPackageBatch -Title 'Install Intel DSA' -Packages @($pkg)
        } else {
            Write-AppLog "ตรวจพบ Intel -> เปิดหน้าดาวน์โหลด Intel Driver Assistant"
            Start-Process $Config.urls.intelDsa
        }
        $matched = $true
    }
    if (-not $matched) { Write-AppLog "ไม่พบค่าย NVIDIA / AMD / Intel อัตโนมัติ" }
})

$Window.FindName('BtnLockWu').Add_Click({
    $wuKey = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
    if (-not (Test-Path $wuKey)) { New-Item -Path $wuKey -Force | Out-Null }
    Set-ItemProperty -Path $wuKey -Name 'ExcludeWUDriversInQualityUpdate' -Value 1 -Type DWord
    Write-AppLog "ล็อกกัน Windows Update ทับไดรเวอร์เรียบร้อย (แพตช์ความปลอดภัยยังอัปเดตปกติ)"
})

$Window.FindName('BtnUnlockWu').Add_Click({
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -Name 'ExcludeWUDriversInQualityUpdate' -ErrorAction SilentlyContinue
    Write-AppLog "ปลดล็อกให้ Windows Update อัปเดตไดรเวอร์ได้ตามเดิมแล้ว"
})

$Window.FindName('BtnBackupDrv').Add_Click({
    $bkDir = Join-Path $env:USERPROFILE 'Desktop\Driver_Backup'
    if (-not (Test-Path $bkDir)) { New-Item -ItemType Directory -Path $bkDir | Out-Null }
    Write-AppLog "กำลังแบ็กอัปไดรเวอร์ทั้งหมดไปที่ $bkDir ..."
    Start-ConsoleTask -Title 'Backup Installed Drivers' -ScriptBody "pnputil /export-driver * '$bkDir'"
})

$Window.FindName('BtnInstSdio').Add_Click({
    Install-WingetPackageBatch -Title 'Install SDIO' -Packages @([PSCustomObject]@{ id = $Config.driverTools.sdio; source = 'winget'; name = 'Snappy Driver Installer Origin' })
})

$Window.FindName('BtnInstDdu').Add_Click({
    Install-WingetPackageBatch -Title 'Install DDU' -Packages @([PSCustomObject]@{ id = $Config.driverTools.ddu; source = 'winget'; name = 'Display Driver Uninstaller (DDU)' })
})

$Window.FindName('BtnOpenRgb').Add_Click({
    Install-WingetPackageBatch -Title 'Install OpenRGB' -Packages @([PSCustomObject]@{ id = $Config.rgbTools.openrgb; source = 'winget'; name = 'OpenRGB' })
})

$Window.FindName('BtnSignalRgb').Add_Click({
    Install-WingetPackageBatch -Title 'Install SignalRGB' -Packages @([PSCustomObject]@{ id = $Config.rgbTools.signalrgb; source = 'winget'; name = 'SignalRGB' })
})

$Window.FindName('BtnNvClean').Add_Click({
    Install-WingetPackageBatch -Title 'Install NVCleanstall' -Packages @([PSCustomObject]@{ id = $Config.rgbTools.nvcleanstall; source = 'winget'; name = 'NVCleanstall' })
})

$Window.FindName('BtnMbSoftware').Add_Click({
    $mb = (Get-CimInstance Win32_BaseBoard | Select-Object -First 1).Manufacturer
    Write-AppLog "ตรวจพบเมนบอร์ด: $mb"
    if ($mb -match 'ASUS') { Start-Process $Config.urls.asus }
    elseif ($mb -match 'MSI|Micro-Star') { Start-Process $Config.urls.msi }
    elseif ($mb -match 'GIGABYTE') { Start-Process $Config.urls.gigabyte }
    elseif ($mb -match 'ASRock') { Start-Process $Config.urls.asrock }
    else {
        [System.Windows.MessageBox]::Show("ยี่ห้อเมนบอร์ด ($mb) ไม่ตรง 4 ค่ายหลัก แนะนำใช้ OpenRGB แทนครับ", $Config.appName, 'OK', 'Information') | Out-Null
    }
})

# Panel 3 Actions
$Window.FindName('BtnFreezeFull').Add_Click({
    Apply-FreezeAndPowerTweaks -FullCleanUi $false
    Write-AppLog "รีสตาร์ทบริการเสียง Windows..."
    Stop-Service Audiosrv -Force -ErrorAction SilentlyContinue
    Stop-Service AudioEndpointBuilder -Force -ErrorAction SilentlyContinue
    Start-Service AudioEndpointBuilder -ErrorAction SilentlyContinue
    Start-Service Audiosrv -ErrorAction SilentlyContinue
    $diag = Export-FreezeDiagLog
    Write-AppLog "เปิดหน้าต่างซ่อมไฟล์ Windows (DISM + SFC)..."
    Start-ConsoleTask -Title 'Repair Windows System Files (DISM + SFC)' -ScriptBody "Write-Host 'Running DISM RestoreHealth...' -ForegroundColor Cyan`r`nDISM /Online /Cleanup-Image /RestoreHealth`r`nWrite-Host 'Running SFC /scannow...' -ForegroundColor Cyan`r`nsfc /scannow`r`nWrite-Host 'Diagnostic Log: $diag' -ForegroundColor Yellow"
})

$Window.FindName('BtnFreezeQuick').Add_Click({
    Apply-FreezeAndPowerTweaks -FullCleanUi $false
    Write-AppLog "รีสตาร์ทบริการเสียง Windows..."
    Stop-Service Audiosrv -Force -ErrorAction SilentlyContinue
    Stop-Service AudioEndpointBuilder -Force -ErrorAction SilentlyContinue
    Start-Service AudioEndpointBuilder -ErrorAction SilentlyContinue
    Start-Service Audiosrv -ErrorAction SilentlyContinue
    Write-AppLog "แก้ไขตั้งค่า + รีสตาร์ทระบบเสียงเรียบร้อย (แนะนำรีสตาร์ทเครื่อง 1 ครั้ง)"
})

$Window.FindName('BtnFreezeDiag').Add_Click({
    $diag = Export-FreezeDiagLog
    Start-Process notepad.exe $diag
})

# Panel 4 Actions
$Window.FindName('BtnHealthReport').Add_Click({
    $rpt = Join-Path $env:USERPROFILE 'Desktop\PC_Health_Report.txt'
    Write-AppLog "กำลังสร้างรายงานสุขภาพเครื่อง..."
    $sb = New-Object System.Text.StringBuilder
    $null = $sb.AppendLine("=== PC HEALTH & SPEC REPORT ===")
    $null = $sb.AppendLine("Generated: $(Get-Date)")
    $null = $sb.AppendLine("")
    $null = $sb.AppendLine("=== OS & UPTIME ===")
    $null = $sb.AppendLine((Get-CimInstance Win32_OperatingSystem | Select-Object Caption,OSArchitecture,Version,BuildNumber,LastBootUpTime | Format-List | Out-String))
    $null = $sb.AppendLine("=== MAINBOARD & BIOS ===")
    $null = $sb.AppendLine((Get-CimInstance Win32_BaseBoard | Select-Object Manufacturer,Product,Version | Format-List | Out-String))
    $null = $sb.AppendLine((Get-CimInstance Win32_BIOS | Select-Object SMBIOSBIOSVersion,ReleaseDate | Format-List | Out-String))
    $null = $sb.AppendLine("=== CPU ===")
    $null = $sb.AppendLine((Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors,MaxClockSpeed | Format-List | Out-String))
    $null = $sb.AppendLine("=== RAM ===")
    $null = $sb.AppendLine((Get-CimInstance Win32_PhysicalMemory | Select-Object DeviceLocator,@{N='GB';E={[math]::Round($_.Capacity/1GB,2)}},Speed,ConfiguredClockSpeed,Manufacturer,PartNumber | Format-Table -AutoSize | Out-String))
    $null = $sb.AppendLine("=== GPU ===")
    $null = $sb.AppendLine((Get-CimInstance Win32_VideoController | Select-Object Name,@{N='VRAM_GB';E={[math]::Round($_.AdapterRAM/1GB,2)}},DriverVersion,DriverDate | Format-Table -AutoSize | Out-String))
    $null = $sb.AppendLine("=== DISK HEALTH & SMART ===")
    $disks = Get-PhysicalDisk | ForEach-Object {
        $rc = $_ | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
        [PSCustomObject]@{ Name=$_.FriendlyName; Type=$_.MediaType; SizeGB=[math]::Round($_.Size/1GB,0); Health=$_.HealthStatus; Op=$_.OperationalStatus; TempC=$rc.Temperature; WearPct=$rc.Wear; ReadErr=$rc.ReadErrorsTotal }
    }
    $null = $sb.AppendLine(($disks | Format-Table -AutoSize | Out-String))
    $null = $sb.AppendLine("=== BATTERY HEALTH ===")
    $bf = Get-CimInstance -Namespace root\wmi -ClassName BatteryFullChargedCapacity -ErrorAction SilentlyContinue
    $bs = Get-CimInstance -Namespace root\wmi -ClassName BatteryStaticData -ErrorAction SilentlyContinue
    if ($bf -and $bs -and $bs.DesignedCapacity -gt 0) {
        $pct = [math]::Round(($bf.FullChargedCapacity / $bs.DesignedCapacity) * 100, 1)
        $null = $sb.AppendLine("Battery Health: $pct% (Full=$($bf.FullChargedCapacity) mWh / Design=$($bs.DesignedCapacity) mWh)")
    } else {
        $null = $sb.AppendLine("No battery detected (Desktop PC or unsupported).")
    }
    $null = $sb.AppendLine("")
    $null = $sb.AppendLine("=== BSOD MINIDUMPS ===")
    if (Test-Path 'C:\Windows\Minidump') {
        $dmps = Get-ChildItem 'C:\Windows\Minidump\*.dmp' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 10 Name,LastWriteTime,Length
        $null = $sb.AppendLine($(if ($dmps) { $dmps | Format-Table -AutoSize | Out-String } else { "No BSOD minidump files found." }))
    } else {
        $null = $sb.AppendLine("No Minidump folder (No BSOD recorded).")
    }
    $null = $sb.AppendLine("=== HARDWARE / CRASH EVENTS (TOP 30) ===")
    $evts = Get-WinEvent -FilterHashtable @{LogName='System'} -MaxEvents 400 -ErrorAction SilentlyContinue |
        Where-Object { ($_.ProviderName -match 'WHEA|Kernel-Power|BugCheck|Display|nvlddmkm|amdkmdag|stornvme|disk|nvme') -or ($_.Id -in 18,19,41,1001,4101,129,153,7,11) } |
        Select-Object -First 30 TimeCreated,Id,LevelDisplayName,ProviderName,Message
    $null = $sb.AppendLine(($evts | Format-List | Out-String))
    [System.IO.File]::WriteAllText($rpt, $sb.ToString(), (New-Object System.Text.UTF8Encoding($true)))
    Write-AppLog "สร้างรายงานเรียบร้อย: $rpt"
    Start-Process notepad.exe $rpt
})

$Window.FindName('BtnQuickBench').Add_Click({
    $benchRpt = Join-Path $env:USERPROFILE 'Desktop\PC_QuickBench_Report.txt'
    $script = @"
`$out = '$benchRpt'
"=== PC QUICK AUTO-TEST REPORT ($(Get-Date)) ===" | Out-File -FilePath `$out -Encoding utf8
Write-Host '[1/3] Testing CPU (winsat cpu -compression)...' -ForegroundColor Cyan
winsat cpu -compression | Tee-Object -FilePath `$out -Append
Write-Host '[2/3] Testing RAM (winsat mem)...' -ForegroundColor Cyan
winsat mem | Tee-Object -FilePath `$out -Append
Write-Host '[3/3] Testing Disk C: (winsat disk -drive c)...' -ForegroundColor Cyan
winsat disk -drive c | Tee-Object -FilePath `$out -Append
Write-Host "Saved to: `$out" -ForegroundColor Green
Start-Process notepad.exe `$out
"@
    Write-AppLog "เปิดหน้าต่าง Quick Auto-Test (CPU / RAM / Disk)..."
    Start-ConsoleTask -Title 'Quick Auto-Test (CPU / RAM / Disk)' -ScriptBody $script
})

$Window.FindName('BtnChkdsk').Add_Click({
    Write-AppLog "เปิดหน้าต่างสแกนดิสก์ C: ออนไลน์..."
    Start-ConsoleTask -Title 'Online Disk Scan (chkdsk C: /scan)' -ScriptBody "chkdsk C: /scan"
})

$Window.FindName('BtnMdsched').Add_Click({
    Write-AppLog "เปิด Windows Memory Diagnostic (mdsched.exe)..."
    Start-Process mdsched.exe
})

# Sidebar Revert All
$Window.FindName('BtnRevertAll').Add_Click({
    $ans = [System.Windows.MessageBox]::Show("ต้องการคืนค่าการตั้งค่าทั้งหมดกลับเป็นค่าเริ่มต้นของ Windows ใช่หรือไม่?", $Config.appName, 'YesNo', 'Question')
    if ($ans -ne 'Yes') { return }

    Write-AppLog "กำลังคืนค่าเริ่มต้นของ Windows..."
    & powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e 2>$null | Out-Null
    & powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1 2>$null | Out-Null
    & powercfg /setdcvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 1 2>$null | Out-Null
    & powercfg /setacvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 1 2>$null | Out-Null
    & powercfg /setdcvalueindex SCHEME_CURRENT 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 1 2>$null | Out-Null
    & powercfg /setactive SCHEME_CURRENT 2>$null | Out-Null

    Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name 'HiberbootEnabled' -Value 1 -Type DWord
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\Dwm' -Name 'OverlayTestMode' -ErrorAction SilentlyContinue

    Set-ItemProperty -Path 'HKCU:\Control Panel\Mouse' -Name 'MouseSpeed' -Value '1' -Type String
    Set-ItemProperty -Path 'HKCU:\Control Panel\Mouse' -Name 'MouseThreshold1' -Value '6' -Type String
    Set-ItemProperty -Path 'HKCU:\Control Panel\Mouse' -Name 'MouseThreshold2' -Value '10' -Type String
    Set-ItemProperty -Path 'HKCU:\Control Panel\Accessibility\StickyKeys' -Name 'Flags' -Value '510' -Type String

    Remove-ItemProperty -Path 'HKCU:\Software\Policies\Microsoft\Windows\Explorer' -Name 'DisableSearchBoxSuggestions' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh' -Name 'AllowNewsAndInterests' -ErrorAction SilentlyContinue

    $advKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'
    Set-ItemProperty -Path $advKey -Name 'HideFileExt' -Value 1 -Type DWord
    Set-ItemProperty -Path $advKey -Name 'LaunchTo' -Value 2 -Type DWord
    Set-ItemProperty -Path $advKey -Name 'TaskbarDa' -Value 1 -Type DWord

    $uacKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
    Set-ItemProperty -Path $uacKey -Name 'ConsentPromptBehaviorAdmin' -Value 5 -Type DWord
    Set-ItemProperty -Path $uacKey -Name 'PromptOnSecureDesktop' -Value 1 -Type DWord
    Set-ItemProperty -Path $uacKey -Name 'EnableLUA' -Value 1 -Type DWord

    $odExe = Join-Path $env:LOCALAPPDATA 'Microsoft\OneDrive\OneDrive.exe'
    if (Test-Path $odExe) {
        Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'OneDrive' -Value "`"$odExe`" /background" -Type String
    }

    $deskKey = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\HideDesktopIcons\NewStartPanel'
    if (Test-Path $deskKey) {
        Set-ItemProperty -Path $deskKey -Name '{20D04FE0-3AEA-1069-A2D8-08002B30309D}' -Value 1 -Type DWord
        Set-ItemProperty -Path $deskKey -Name '{645FF040-5081-101B-9F08-00AA002F954E}' -Value 0 -Type DWord
        Set-ItemProperty -Path $deskKey -Name '{5399E694-6CE5-4D6C-8FCE-1D8870FDCBA0}' -Value 1 -Type DWord
        Set-ItemProperty -Path $deskKey -Name '{59031a47-3f72-44a7-89c5-5595fe6b30ee}' -Value 1 -Type DWord
        Set-ItemProperty -Path $deskKey -Name '{F02C1A0D-BE21-4350-88B0-7367FC96EF3C}' -Value 1 -Type DWord
    }

    Invoke-RefreshExplorer
    Write-AppLog "คืนค่าเริ่มต้นของ Windows เรียบร้อย กรุณารีสตาร์ทเครื่อง 1 ครั้ง"
    [System.Windows.MessageBox]::Show("คืนค่าเริ่มต้นเรียบร้อยแล้ว กรุณารีสตาร์ทเครื่อง 1 ครั้ง", $Config.appName, 'OK', 'Information') | Out-Null
})

Write-AppLog "พร้อมใช้งาน ($Mode Mode) - $($Config.credit)"
$null = $Window.ShowDialog()
