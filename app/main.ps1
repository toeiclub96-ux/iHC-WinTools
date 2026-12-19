param(
    [string]$Mode = 'Local',
    [string]$BaseDir = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'

# Ensure UTF-8 console output when visible
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Drawing

$ConfigPath = Join-Path $BaseDir 'config.json'
if (-not (Test-Path -LiteralPath $ConfigPath)) {
    [System.Windows.MessageBox]::Show("ไม่พบไฟล์ config.json ที่ $ConfigPath", "iHC WinTools Utility", 'OK', 'Error') | Out-Null
    exit 1
}

$Config = Get-Content -LiteralPath $ConfigPath -Raw -Encoding UTF8 | ConvertFrom-Json

function New-AppIcon {
    $bmp = New-Object System.Drawing.Bitmap 64, 64
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit
    $g.Clear([System.Drawing.Color]::Transparent)

    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $r = 14; $w = 60; $h = 60; $x = 2; $y = 2
    $path.AddArc($x, $y, $r, $r, 180, 90)
    $path.AddArc($x + $w - $r, $y, $r, $r, 270, 90)
    $path.AddArc($x + $w - $r, $y + $h - $r, $r, $r, 0, 90)
    $path.AddArc($x, $y + $h - $r, $r, $r, 90, 90)
    $path.CloseFigure()

    $bgBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 30, 35, 42))
    $borderPen = New-Object System.Drawing.Pen ([System.Drawing.Color]::FromArgb(255, 58, 66, 78)), 2
    $accentBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 0, 120, 212))
    $textBrush = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::White)
    $font = New-Object System.Drawing.Font('Segoe UI', 18, [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center

    $g.FillPath($bgBrush, $path)
    $g.SetClip($path)
    $g.FillRectangle($accentBrush, 2, 54, 60, 8)
    $g.ResetClip()
    $g.DrawPath($borderPen, $path)
    $g.DrawString('iHC', $font, $textBrush, (New-Object System.Drawing.RectangleF(2, 2, 60, 54)), $sf)

    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $ms.Position = 0

    $img = New-Object System.Windows.Media.Imaging.BitmapImage
    $img.BeginInit()
    $img.StreamSource = $ms
    $img.CacheOption = [System.Windows.Media.Imaging.BitmapCacheOption]::OnLoad
    $img.EndInit()
    $img.Freeze()

    $sf.Dispose(); $font.Dispose(); $textBrush.Dispose(); $accentBrush.Dispose(); $borderPen.Dispose(); $bgBrush.Dispose()
    $path.Dispose(); $g.Dispose(); $bmp.Dispose(); $ms.Dispose()
    return $img
}

[string]$XAML = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="iHC WinTools Utility"
        Width="1020" Height="740" MinWidth="860" MinHeight="620"
        WindowStartupLocation="CenterScreen"
        UseLayoutRounding="True"
        SnapsToDevicePixels="True"
        TextOptions.TextFormattingMode="Display"
        Background="#F8FAFC"
        Foreground="#0F172A"
        FontFamily="Segoe UI, Leelawadee UI"
        FontSize="13">
    <Window.Resources>
        <!-- Design Tokens -->
        <SolidColorBrush x:Key="BgAppBrush" Color="#F8FAFC"/>
        <SolidColorBrush x:Key="BgSurfaceBrush" Color="#FFFFFF"/>
        <SolidColorBrush x:Key="BgSidebarBrush" Color="#F1F5F9"/>
        <SolidColorBrush x:Key="BgActiveNavBrush" Color="#EFF6FF"/>
        <SolidColorBrush x:Key="BgHoverNavBrush" Color="#E2E8F0"/>
        <SolidColorBrush x:Key="BorderSubtleBrush" Color="#E2E8F0"/>
        <SolidColorBrush x:Key="BorderControlBrush" Color="#CBD5E1"/>
        <SolidColorBrush x:Key="TextPrimaryBrush" Color="#0F172A"/>
        <SolidColorBrush x:Key="TextSecondaryBrush" Color="#475569"/>
        <SolidColorBrush x:Key="TextMutedBrush" Color="#64748B"/>
        <SolidColorBrush x:Key="AccentBrush" Color="#0067C0"/>
        <SolidColorBrush x:Key="AccentHoverBrush" Color="#005A9E"/>
        <SolidColorBrush x:Key="AccentPressedBrush" Color="#004578"/>
        <SolidColorBrush x:Key="FocusRingBrush" Color="#60A5FA"/>
        <SolidColorBrush x:Key="DangerTextBrush" Color="#B91C1C"/>
        <SolidColorBrush x:Key="DangerBorderBrush" Color="#FCA5A5"/>
        <SolidColorBrush x:Key="DangerHoverBrush" Color="#FEF2F2"/>

        <Style TargetType="ToolTip">
            <Setter Property="Background" Value="{StaticResource BgSurfaceBrush}"/>
            <Setter Property="Foreground" Value="{StaticResource TextPrimaryBrush}"/>
            <Setter Property="BorderBrush" Value="{StaticResource BorderControlBrush}"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Padding" Value="10,8"/>
            <Setter Property="MaxWidth" Value="340"/>
            <Setter Property="ContentTemplate">
                <Setter.Value>
                    <DataTemplate>
                        <TextBlock Text="{Binding}" TextWrapping="Wrap" MaxWidth="320" FontSize="12" LineHeight="17"/>
                    </DataTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="CardStyle" TargetType="Border">
            <Setter Property="Background" Value="{StaticResource BgSurfaceBrush}"/>
            <Setter Property="BorderBrush" Value="{StaticResource BorderSubtleBrush}"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="CornerRadius" Value="8"/>
            <Setter Property="Padding" Value="16"/>
            <Setter Property="Margin" Value="0,0,0,14"/>
        </Style>

        <Style x:Key="PrimaryBtn" TargetType="Button">
            <Setter Property="Background" Value="{StaticResource AccentBrush}"/>
            <Setter Property="Foreground" Value="#FFFFFF"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="MinHeight" Value="38"/>
            <Setter Property="Padding" Value="14,8"/>
            <Setter Property="FontWeight" Value="SemiBold"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <ControlTemplate.Resources>
                            <Style TargetType="TextBlock">
                                <Setter Property="TextWrapping" Value="Wrap"/>
                                <Setter Property="TextAlignment" Value="Center"/>
                            </Style>
                        </ControlTemplate.Resources>
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="Transparent" BorderThickness="2" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="{StaticResource AccentHoverBrush}"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="{StaticResource AccentPressedBrush}"/>
                            </Trigger>
                            <Trigger Property="IsKeyboardFocused" Value="True">
                                <Setter TargetName="Bd" Property="BorderBrush" Value="{StaticResource FocusRingBrush}"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="SecondaryBtn" TargetType="Button">
            <Setter Property="Background" Value="{StaticResource BgSurfaceBrush}"/>
            <Setter Property="Foreground" Value="{StaticResource TextPrimaryBrush}"/>
            <Setter Property="BorderBrush" Value="{StaticResource BorderControlBrush}"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="MinHeight" Value="38"/>
            <Setter Property="Padding" Value="13,7"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <ControlTemplate.Resources>
                            <Style TargetType="TextBlock">
                                <Setter Property="TextWrapping" Value="Wrap"/>
                                <Setter Property="TextAlignment" Value="Center"/>
                            </Style>
                        </ControlTemplate.Resources>
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="{StaticResource BgAppBrush}"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="#94A3B8"/>
                            </Trigger>
                            <Trigger Property="IsPressed" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="{StaticResource BorderSubtleBrush}"/>
                            </Trigger>
                            <Trigger Property="IsKeyboardFocused" Value="True">
                                <Setter TargetName="Bd" Property="BorderBrush" Value="{StaticResource AccentBrush}"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="CompactSecondaryBtn" TargetType="Button" BasedOn="{StaticResource SecondaryBtn}">
            <Setter Property="MinHeight" Value="28"/>
            <Setter Property="Padding" Value="10,4"/>
            <Setter Property="FontSize" Value="12"/>
        </Style>

        <Style x:Key="CompactPrimaryBtn" TargetType="Button" BasedOn="{StaticResource PrimaryBtn}">
            <Setter Property="MinHeight" Value="30"/>
            <Setter Property="Padding" Value="12,5"/>
            <Setter Property="FontSize" Value="12"/>
        </Style>

        <Style x:Key="DangerBtn" TargetType="Button">
            <Setter Property="Background" Value="{StaticResource BgSurfaceBrush}"/>
            <Setter Property="Foreground" Value="{StaticResource DangerTextBrush}"/>
            <Setter Property="BorderBrush" Value="{StaticResource DangerBorderBrush}"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="MinHeight" Value="38"/>
            <Setter Property="Padding" Value="12,7"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <ControlTemplate.Resources>
                            <Style TargetType="TextBlock">
                                <Setter Property="TextWrapping" Value="Wrap"/>
                                <Setter Property="TextAlignment" Value="Center"/>
                            </Style>
                        </ControlTemplate.Resources>
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="{StaticResource DangerHoverBrush}"/>
                                <Setter TargetName="Bd" Property="BorderBrush" Value="{StaticResource DangerTextBrush}"/>
                            </Trigger>
                            <Trigger Property="IsKeyboardFocused" Value="True">
                                <Setter TargetName="Bd" Property="BorderBrush" Value="{StaticResource DangerTextBrush}"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style x:Key="NavBtn" TargetType="Button">
            <Setter Property="Background" Value="Transparent"/>
            <Setter Property="Foreground" Value="{StaticResource TextPrimaryBrush}"/>
            <Setter Property="BorderThickness" Value="0"/>
            <Setter Property="HorizontalContentAlignment" Value="Left"/>
            <Setter Property="Padding" Value="10,10"/>
            <Setter Property="Margin" Value="0,2"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border x:Name="Bd" Background="{TemplateBinding Background}" BorderBrush="Transparent" BorderThickness="1" CornerRadius="6" Padding="{TemplateBinding Padding}">
                            <Grid>
                                <Grid.ColumnDefinitions>
                                    <ColumnDefinition Width="Auto"/>
                                    <ColumnDefinition Width="*"/>
                                </Grid.ColumnDefinitions>
                                <Border x:Name="ActiveBar" Grid.Column="0" Width="3" Height="18" CornerRadius="2" Background="{StaticResource AccentBrush}" Margin="0,0,8,0" Visibility="Collapsed" VerticalAlignment="Center"/>
                                <ContentPresenter Grid.Column="1" HorizontalAlignment="Left" VerticalAlignment="Center"/>
                            </Grid>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsMouseOver" Value="True">
                                <Setter TargetName="Bd" Property="Background" Value="{StaticResource BgHoverNavBrush}"/>
                            </Trigger>
                            <Trigger Property="IsKeyboardFocused" Value="True">
                                <Setter TargetName="Bd" Property="BorderBrush" Value="{StaticResource FocusRingBrush}"/>
                            </Trigger>
                            <Trigger Property="Tag" Value="Active">
                                <Setter TargetName="Bd" Property="Background" Value="{StaticResource BgActiveNavBrush}"/>
                                <Setter TargetName="ActiveBar" Property="Visibility" Value="Visible"/>
                                <Setter Property="Foreground" Value="{StaticResource AccentBrush}"/>
                                <Setter Property="FontWeight" Value="SemiBold"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>

        <Style TargetType="CheckBox">
            <Setter Property="Margin" Value="0,5"/>
            <Setter Property="Foreground" Value="{StaticResource TextPrimaryBrush}"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
        </Style>
    </Window.Resources>

    <Grid Background="{StaticResource BgAppBrush}">
        <Grid.RowDefinitions>
            <RowDefinition Height="64"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="140"/>
        </Grid.RowDefinitions>

        <!-- Top Header -->
        <Border Grid.Row="0" Background="{StaticResource BgSurfaceBrush}" BorderBrush="{StaticResource BorderSubtleBrush}" BorderThickness="0,0,0,1" Padding="20,10">
            <DockPanel LastChildFill="False">
                <StackPanel DockPanel.Dock="Left" Orientation="Horizontal" VerticalAlignment="Center">
                    <Border Width="34" Height="34" CornerRadius="7" Background="#1E232A" BorderBrush="#3A424E" BorderThickness="1" Margin="0,0,12,0" VerticalAlignment="Center" ClipToBounds="True">
                        <Grid>
                            <TextBlock Text="iHC" FontSize="11.5" FontWeight="Bold" Foreground="#FFFFFF" HorizontalAlignment="Center" VerticalAlignment="Center" Margin="0,0,0,3"/>
                            <Border Height="4" VerticalAlignment="Bottom" Background="#0078D4"/>
                        </Grid>
                    </Border>
                    <StackPanel VerticalAlignment="Center">
                        <TextBlock x:Name="TxtAppTitle" Text="iHC WinTools Utility" FontSize="17" FontWeight="Bold" Foreground="{StaticResource TextPrimaryBrush}"/>
                        <TextBlock Text="เครื่องมือช่วยตั้งค่า ตรวจอาการ และแก้ปัญหา Windows 10 / 11 (ชี้เมาส์ที่ปุ่มเพื่อดูวิธีใช้)" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}"/>
                    </StackPanel>
                </StackPanel>
                <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                    <Button x:Name="BtnManual" Content="คู่มือ" Style="{StaticResource CompactSecondaryBtn}" Margin="0,0,8,0"
                            ToolTip="เปิดคู่มือการใช้งานสั้นๆ วิธีรีเซ็ต Windows และความหมายของแต่ละปุ่ม"/>
                    <Border Background="{StaticResource BgActiveNavBrush}" BorderBrush="#BFDBFE" BorderThickness="1" CornerRadius="5" Padding="9,4" Margin="0,0,8,0">
                        <TextBlock x:Name="TxtVersionBadge" Text="v1.6.1" FontSize="11.5" FontWeight="SemiBold" Foreground="{StaticResource AccentBrush}"/>
                    </Border>
                    <Border Background="{StaticResource BgSidebarBrush}" BorderBrush="{StaticResource BorderControlBrush}" BorderThickness="1" CornerRadius="5" Padding="9,4">
                        <TextBlock x:Name="TxtModeBadge" Text="Local" FontSize="11.5" FontWeight="Medium" Foreground="{StaticResource TextSecondaryBrush}"/>
                    </Border>
                </StackPanel>
            </DockPanel>
        </Border>

        <!-- Startup Smart Strip -->
        <Border Grid.Row="1" Background="#FFFFFF" BorderBrush="{StaticResource BorderSubtleBrush}" BorderThickness="0,0,0,1" Padding="20,7">
            <DockPanel LastChildFill="True">
                <Button x:Name="BtnRefreshSummary" DockPanel.Dock="Right" Content="รีเฟรช" Style="{StaticResource CompactSecondaryBtn}" Margin="10,0,0,0"
                        ToolTip="อัปเดตข้อมูลสภาพเครื่องและป้ายเตือนด่วนล่าสุด"/>
                <WrapPanel Orientation="Horizontal" VerticalAlignment="Center">
                    <TextBlock x:Name="TxtSysSummary" Text="กำลังตรวจสอบสภาพเครื่อง..." FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" VerticalAlignment="Center" Margin="0,2,10,2"/>
                    <WrapPanel x:Name="PanelAlertPills" Orientation="Horizontal" VerticalAlignment="Center"/>
                </WrapPanel>
            </DockPanel>
        </Border>

        <!-- Main Body -->
        <Grid Grid.Row="2">
            <Grid.ColumnDefinitions>
                <ColumnDefinition Width="248"/>
                <ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>

            <!-- Left Sidebar -->
            <Border Grid.Column="0" Background="{StaticResource BgSidebarBrush}" BorderBrush="{StaticResource BorderSubtleBrush}" BorderThickness="0,0,1,0" Padding="12,14">
                <DockPanel LastChildFill="True">
                    <StackPanel DockPanel.Dock="Bottom">
                        <Separator Margin="0,8,0,10" Background="{StaticResource BorderSubtleBrush}"/>
                        <Button x:Name="BtnRevertAll" Style="{StaticResource DangerBtn}" Margin="0,0,0,10"
                                ToolTip="ยกเลิกเฉพาะการตั้งค่าที่ปรับไป (เช่น พลังงาน, ไอคอนหน้าจอ, UAC) กลับเป็นค่าเดิม — ไม่ลบไฟล์หรือโปรแกรมในเครื่อง (ต้องใส่ PIN)">
                            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                <Path Width="13" Height="13" Stretch="Uniform" Margin="0,0,7,0" VerticalAlignment="Center"
                                      Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.8"
                                      StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                      Data="M 5,11 H 19 V 20 H 5 Z M 8,11 V 7 A 4,4 0 0 1 16,7 V 11"/>
                                <TextBlock Text="ยกเลิกการตั้งค่าที่ปรับไป" VerticalAlignment="Center"/>
                            </StackPanel>
                        </Button>
                        <TextBlock HorizontalAlignment="Center" Margin="0,2,0,0">
                            <Run x:Name="RunCreditPrefix" Text="Powered by " FontSize="11" Foreground="#64748B"/><Run x:Name="RunCreditBrand" Text="Toei · iHC" FontSize="12" FontWeight="SemiBold" Foreground="#0F172A"/>
                        </TextBlock>
                    </StackPanel>

                    <StackPanel DockPanel.Dock="Top">
                        <TextBlock Text="หมวดเครื่องมือ" FontSize="11.5" FontWeight="SemiBold" Foreground="{StaticResource TextMutedBrush}" Margin="10,0,0,8"/>

                        <Button x:Name="NavSetup" Style="{StaticResource NavBtn}">
                            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                <Path Width="16" Height="16" Stretch="Uniform" Margin="0,0,10,0" VerticalAlignment="Center"
                                      Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.7"
                                      StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                      Data="M 4,6 H 20 M 4,12 H 20 M 4,18 H 20 M 9,4 V 8 M 15,10 V 14 M 11,16 V 20"/>
                                <TextBlock Text="ตั้งค่าหลังลง Windows" VerticalAlignment="Center"/>
                            </StackPanel>
                        </Button>

                        <Button x:Name="NavAdmin" Style="{StaticResource NavBtn}">
                            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                <Path Width="16" Height="16" Stretch="Uniform" Margin="0,0,10,0" VerticalAlignment="Center"
                                      Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.7"
                                      StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                      Data="M 4,5 H 20 A 2,2 0 0 1 22,7 V 17 A 2,2 0 0 1 20,19 H 4 A 2,2 0 0 1 2,17 V 7 A 2,2 0 0 1 4,5 Z M 7,10 L 10,12.5 L 7,15 M 12,15 H 16"/>
                                <TextBlock Text="แอดมิน &amp; แก้เคสด่วน" VerticalAlignment="Center"/>
                            </StackPanel>
                        </Button>

                        <Button x:Name="NavDriver" Style="{StaticResource NavBtn}">
                            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                <Path Width="16" Height="16" Stretch="Uniform" Margin="0,0,10,0" VerticalAlignment="Center"
                                      Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.7"
                                      StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                      Data="M 7,7 H 17 V 17 H 7 Z M 10,3 V 7 M 14,3 V 7 M 10,17 V 21 M 14,17 V 21 M 3,10 H 7 M 3,14 H 7 M 17,10 H 21 M 17,14 H 21"/>
                                <TextBlock Text="ไดรเวอร์ &amp; ปรับไฟ RGB" VerticalAlignment="Center"/>
                            </StackPanel>
                        </Button>

                        <Button x:Name="NavFreeze" Style="{StaticResource NavBtn}">
                            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                <Path Width="16" Height="16" Stretch="Uniform" Margin="0,0,10,0" VerticalAlignment="Center"
                                      Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.7"
                                      StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                      Data="M 13,2 L 4,14 H 12 L 11,22 L 20,10 H 12 Z"/>
                                <TextBlock Text="แก้ค้าง เสียงช็อต &amp; เกม" VerticalAlignment="Center"/>
                            </StackPanel>
                        </Button>

                        <Button x:Name="NavHealth" Style="{StaticResource NavBtn}">
                            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                <Path Width="16" Height="16" Stretch="Uniform" Margin="0,0,10,0" VerticalAlignment="Center"
                                      Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.7"
                                      StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                      Data="M 3,12 H 7 L 10,4 L 14,20 L 17,12 H 21"/>
                                <TextBlock Text="เช็กสเปก &amp; เทสต์เครื่อง" VerticalAlignment="Center"/>
                            </StackPanel>
                        </Button>
                    </StackPanel>
                </DockPanel>
            </Border>

            <!-- Right Content Panels -->
            <Grid Grid.Column="1" Margin="20,16,20,8">
                <!-- Panel 1: Post-Install Setup -->
                <ScrollViewer x:Name="PanelSetup" VerticalScrollBarVisibility="Auto">
                    <StackPanel>
                        <TextBlock Text="ตั้งค่าหลังลง Windows 10 / 11" FontSize="17" FontWeight="SemiBold" Foreground="{StaticResource TextPrimaryBrush}" Margin="0,0,0,12"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ตั้งค่าพื้นฐานที่จำเป็น (สร้างจุดสำรองระบบให้ก่อนแก้)" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="ตั้งค่าภาษาไทย เวลา ไอคอนหน้าจอ และความลื่นของ Windows ครบในคลิกเดียว" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,8"/>
                                <CheckBox x:Name="ChkLang" IsChecked="True" Content="ตั้งภาษาไทย + ปุ่มตัวหนอน (~) เปลี่ยนภาษา + เวลาไทย + แก้โปรแกรมเก่าเป็นภาษาต่างดาว"
                                          ToolTip="เพิ่มคีย์บอร์ดไทย-อังกฤษ ตั้งปุ่ม ~ สลับภาษา ตั้งเวลาไทย (UTC+7) และตั้งภาษาไทยสำหรับโปรแกรมเก่า (Non-Unicode)"/>
                                <CheckBox x:Name="ChkDesktop" IsChecked="True" Content="โชว์ไอคอนหน้าจอ (This PC, ถังขยะ, Control Panel, โฟลเดอร์ผู้ใช้) + โชว์นามสกุลไฟล์"
                                          ToolTip="นำไอคอนสำคัญมาวางหน้าจอ เปิดโชว์นามสกุลไฟล์ (.exe / .jpg) กันกดไฟล์ปลอม และเปิด Explorer หน้า This PC"/>
                                <CheckBox x:Name="ChkNoArrow" IsChecked="False" Content="ลบลูกศรตรงมุมไอคอนหน้าจอ (Shortcut Arrow)"
                                          ToolTip="ซ่อนลูกศรเล็กๆ ตรงมุมซ้ายล่างของไอคอน Shortcut บนหน้าจอให้ดูสะอาดตา (ใช้ไอคอนโปร่งใส ไม่เกิดกรอบดำ และคืนค่าได้ตลอด)"/>
                                <CheckBox x:Name="ChkPerf" IsChecked="True" Content="ปรับเครื่องลื่น ลดอาการกระตุก/เสียงช็อต + เมาส์นิ่ง + ปิดโฆษณา / Widget / OneDrive เปิดเอง"
                                          ToolTip="ตั้ง High Performance, ปิดโหมดประหยัดไฟ USB/PCIe/MPO, ปิดเร่งความเร็วเมาส์, ปิดโฆษณา Start/Widget และปิด OneDrive เปิดเองตอนเปิดเครื่อง"/>
                                <CheckBox x:Name="ChkUAC" IsChecked="True" Content="ไม่ต้องเด้งถาม Yes/No กวนใจเวลาเปิดโปรแกรม (ปิดแจ้งเตือน UAC)"
                                          ToolTip="ปรับแถบ UAC ลงต่ำสุดเป็น Never notify ไม่ให้เด้งถามกวนใจ (คงความเข้ากันได้กับแอป Microsoft Store)"/>
                                <TextBlock Text="หมายเหตุ: แนะนำให้รีสตาร์ทเครื่อง 1 ครั้งหลังตั้งค่าเสร็จ เพื่อให้ปุ่ม ~ และภาษาไทยทำงานครบ" FontSize="11.5" Foreground="{StaticResource TextMutedBrush}" Margin="22,2,0,12"/>
                                <StackPanel Orientation="Horizontal">
                                    <Button x:Name="BtnApplySetup" Content="เริ่มตั้งค่าตามที่เลือก" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,0"
                                            ToolTip="สร้างจุดสำรองระบบ แล้วตั้งค่าเฉพาะหัวข้อที่ติ๊กถูกไว้ด้านบนทั้งหมดในรอบเดียว"/>
                                    <Button x:Name="BtnToggleShortcutArrow" Content="ลบลูกศรไอคอนหน้าจอ" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="สลับซ่อนหรือแสดงลูกศรตรงมุมไอคอน Shortcut บนหน้าจอทันที (คลิกเดียวสลับได้ตลอด ไม่เกิดกรอบดำ)"/>
                                    <Button x:Name="BtnRestartExplorer" Content="รีสตาร์ทหน้าจอ Explorer" Style="{StaticResource SecondaryBtn}"
                                            ToolTip="ใช้รีเฟรชหน้าจอ Desktop และแถบ Taskbar ทันทีเมื่อไอคอนยังไม่ขึ้นหรือแถบล่างค้าง"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,2">
                                    <TextBlock Text="ติดตั้งโปรแกรมพื้นฐานอัตโนมัติ (ต้องต่อเน็ต)" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                    <StackPanel Orientation="Horizontal" DockPanel.Dock="Right" HorizontalAlignment="Right">
                                        <Button x:Name="BtnAppsAll" Content="เลือกทั้งหมด" Style="{StaticResource CompactSecondaryBtn}" Margin="0,0,6,0"
                                                ToolTip="ติ๊กเลือกโปรแกรมทุกตัวในรายการนี้"/>
                                        <Button x:Name="BtnAppsNone" Content="ไม่เลือก" Style="{StaticResource CompactSecondaryBtn}"
                                                ToolTip="ล้างการติ๊กเลือกทั้งหมด เพื่อเลือกเฉพาะตัวที่ต้องการ"/>
                                    </StackPanel>
                                </DockPanel>
                                <TextBlock Text="โหลดติดตั้งจากแหล่งแท้โดยตรง ไม่มีของแถม (มี UltraViewer, RustDesk และ Malwarebytes ให้เลือกด้วย)" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,8"/>
                                <UniformGrid x:Name="PanelBasicApps" Columns="2" Margin="0,0,0,12"/>
                                <Button x:Name="BtnInstallApps" Content="ติดตั้งโปรแกรมที่เลือก" Style="{StaticResource PrimaryBtn}" HorizontalAlignment="Left"
                                        ToolTip="เปิดหน้าต่างดาวน์โหลดและติดตั้งโปรแกรมที่ติ๊กไว้ทีละตัวอัตโนมัติ (ต้องต่อเน็ต)"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 2: Admin Support & Quick Case Tools -->
                <ScrollViewer x:Name="PanelAdmin" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="เครื่องมือแอดมิน &amp; แก้เคสด่วน" FontSize="17" FontWeight="SemiBold" Foreground="{StaticResource TextPrimaryBrush}" Margin="0,0,0,12"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="เช็กเคสลูกค้า &amp; สำรองระบบ (1 คลิก)" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="ก๊อปปี้สเปกส่งแชท เช็กสิทธิ์เข้าเกม Valorant และสร้างจุดสำรองก่อนแก้เครื่อง" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="3">
                                    <Button x:Name="BtnCopySpec" Content="Copy สรุปสเปกส่งแชท (1 คลิก)" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ดึงรุ่น CPU, เมนบอร์ด, RAM+บัส, การ์ดจอ, SSD และ Windows ก๊อปปี้ไว้ใน Clipboard พร้อมกด Ctrl+V ส่งแชททันที"/>
                                    <Button x:Name="BtnCheckValorant" Content="เช็กพร้อมเล่น Valorant / TPM" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ตรวจใน 3 วินาทีว่าเปิด UEFI, Secure Boot, TPM 2.0 และ Activate Windows แล้วหรือยัง"/>
                                    <Button x:Name="BtnCreateRestore" Content="สร้างจุดสำรองระบบ (Restore Point)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="สร้างจุดย้อนกลับของ Windows ไว้กันเหนียวก่อนลงไดรเวอร์หรือแก้ค่าระบบ"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="แก้เน็ตพัง ล้างไฟล์ขยะ &amp; ลงโปรแกรมรีโมท" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="แก้เข้าเว็บไม่ได้ ติด Proxy ค้าง เพิ่มพื้นที่ไดรฟ์ C: โดยไม่ลบงานลูกค้า" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnNetReset" Content="แก้เน็ตพัง / เข้าเว็บไม่ได้ (ล้างเน็ต + ปิด Proxy)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ล้าง DNS, รีเซ็ต Winsock/IP และปิด Proxy ที่ค้างจาก VPN หรือไวรัส แก้อาการต่อเน็ตได้แต่เข้าเว็บไม่ได้"/>
                                    <Button x:Name="BtnPingTest" Content="เช็ก Ping และเลข IP" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ดูเลข IP/DNS ปัจจุบัน และยิง Ping ทดสอบออกเน็ตว่าหลุดหรือปิงกระโดดไหม"/>
                                    <Button x:Name="BtnCleanTemp" Content="ล้างไฟล์ขยะเพิ่มพื้นที่ C: (ไม่ลบงาน)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ลบเฉพาะไฟล์ขยะชั่วคราว (Temp) และ Shader Cache ของการ์ดจอ ไม่แตะไฟล์บน Desktop/Documents"/>
                                    <Button x:Name="BtnInstUltraViewer" Content="ติดตั้ง UltraViewer" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="โหลดและติดตั้ง UltraViewer อัตโนมัติสำหรับรีโมทช่วยเหลือลูกค้า"/>
                                    <Button x:Name="BtnOpenRustDesk" Content="ติดตั้ง RustDesk (ล่าสุด)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="โหลดและติดตั้ง RustDesk เวอร์ชันล่าสุดอัตโนมัติ"/>
                                    <Button x:Name="BtnOpenWinUpdate" Content="เปิดหน้า Windows Update" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="เปิดหน้าอัปเดตของ Windows เพื่อกดเช็กแพตช์ล่าสุด"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="เปิดหน้าต่างช่างด่วน" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="ทางลัดเปิดหน้าต่างเช็กเครื่องของ Windows ที่แอดมินใช้บ่อย" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="3">
                                    <Button x:Name="BtnOpenRel" Content="ดูกราฟวันคอมดับ/จอฟ้า" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="เปิด Reliability Monitor ดูกราฟย้อนหลังว่าโปรแกรมไหนแฮงก์หรือเครื่องดับวันไหน (อ่านง่ายกว่า Event Viewer)"/>
                                    <Button x:Name="BtnOpenSound" Content="ตั้งค่าไมค์/ลำโพง (Sound)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="เปิดหน้าตั้งค่าเสียงแบบคลาสสิก (mmsys.cpl) ใช้สลับหูฟัง/ไมโครโฟนหลักได้ไว"/>
                                    <Button x:Name="BtnOpenDevMgmt" Content="เช็กไดรเวอร์ (Device Manager)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="เปิดดูรายการอุปกรณ์และเช็กเครื่องหมายตกใจสีเหลืองเวลาไดรเวอร์ไม่ครบ"/>
                                    <Button x:Name="BtnOpenDiskMgmt" Content="จัดการพาร์ติชัน (Disk)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="เปิด Disk Management ดูลูกดิสก์ Format หรือเปลี่ยนตัวอักษรไดรฟ์ใหม่"/>
                                    <Button x:Name="BtnOpenNcpa" Content="ตั้งค่าการ์ดเน็ต (LAN/Wi-Fi)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="เปิดหน้าการ์ดแลนและ Wi-Fi เพื่อตั้งค่า DNS หรือรีเซ็ตการ์ดเน็ต"/>
                                    <Button x:Name="BtnOpenTaskMgr" Content="Task Manager" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="เปิดดูโปรแกรมที่กิน CPU/RAM/Disk สูงผิดปกติ หรือสั่งปิดโปรแกรมที่ค้าง"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <!-- Reset Windows Prep Card -->
                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ล้างเครื่อง / รีเซ็ต Windows ระยะไกล (ข้ามหน้าเลือกประเทศและใส่เมล)" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <Border Background="#FEF2F2" BorderBrush="#FCA5A5" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                                    <TextBlock Text="ใช้ล้างเครื่องลง Windows ใหม่โดยไม่ต้องใช้แฟลชไดรฟ์ — ข้ามหน้าเลือกประเทศและข้ามใส่เมล สร้างผู้ใช้ชื่อ User (ไม่มีรหัส) ให้อัตโนมัติ *คำเตือน: ข้อมูลในเครื่องจะหายทั้งหมด!" FontSize="12" Foreground="#991B1B" TextWrapping="Wrap"/>
                                </Border>
                                <CheckBox x:Name="ChkResetAutoSetup" IsChecked="True" Content="ตั้งค่าหลังลง Windows ให้อัตโนมัติทันทีเมื่อเข้าหน้าจอใหม่"
                                          ToolTip="ตั้งภาษาไทย, ปุ่ม ~, เวลาไทย, ไอคอน 4 ตัว, ความลื่น และปิด UAC ให้อัตโนมัติหลังรีเซ็ตเสร็จ"/>
                                <CheckBox x:Name="ChkResetUltraViewer" IsChecked="False" Content="ลง UltraViewer ให้อัตโนมัติหลังเข้าหน้าจอ (ต้องเสียบสาย LAN)"
                                          ToolTip="โหลดและติดตั้ง UltraViewer อัตโนมัติหลังรีเซ็ตเสร็จ (ทำงานเมื่อมีเน็ต/ต่อสาย LAN)"/>
                                <CheckBox x:Name="ChkResetRustDesk" IsChecked="False" Content="ลง RustDesk ให้อัตโนมัติหลังเข้าหน้าจอ (ต้องเสียบสาย LAN)"
                                          ToolTip="โหลดและติดตั้ง RustDesk อัตโนมัติหลังรีเซ็ตเสร็จ (ทำงานเมื่อมีเน็ต/ต่อสาย LAN)"/>
                                <UniformGrid Columns="2" Margin="0,8,0,0">
                                    <Button x:Name="BtnPrepReset" Style="{StaticResource DangerBtn}" Margin="0,0,8,0"
                                            ToolTip="เช็กความพร้อมเครื่อง -> วางไฟล์ข้ามหน้าตั้งค่า -> เปิดหน้า Reset ของ Windows ให้กดยืนยัน (ต้องใส่ PIN)">
                                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                            <Path Width="13" Height="13" Stretch="Uniform" Margin="0,0,7,0" VerticalAlignment="Center"
                                                  Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.8"
                                                  StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                                  Data="M 5,11 H 19 V 20 H 5 Z M 8,11 V 7 A 4,4 0 0 1 16,7 V 11"/>
                                            <TextBlock Text="ล้างเครื่องรีเซ็ต Windows (ข้ามหน้าตั้งค่า)" VerticalAlignment="Center"/>
                                        </StackPanel>
                                    </Button>
                                    <Button x:Name="BtnClearResetPrep" Content="ยกเลิกการเตรียมล้างเครื่อง (ถ้าเปลี่ยนใจ)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="ลบไฟล์ที่เตรียมไว้ใน C:\Recovery\AutoApply ออกให้สะอาด หากกดเตรียมไว้แล้วเปลี่ยนใจไม่รีเซ็ต"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 3: Drivers & RGB -->
                <ScrollViewer x:Name="PanelDriver" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="จัดการไดรเวอร์ &amp; ปรับไฟ RGB" FontSize="17" FontWeight="SemiBold" Foreground="{StaticResource TextPrimaryBrush}" Margin="0,0,0,12"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="จัดการไดรเวอร์ &amp; ล้างไดรเวอร์การ์ดจอ (ไม่ชน Windows Update)" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="ลงไดรเวอร์ให้ครบและนิ่ง หรือล้างไดรเวอร์การ์ดจอเก่าออกให้หมดจด" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnScanHW" Content="เช็กสเปกและไดรเวอร์ที่ขาด" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="เช็กชื่อเมนบอร์ด/CPU/การ์ดจอ ตรวจหาอุปกรณ์ที่ขาดไดรเวอร์ และดูว่าล็อกกัน Windows Update ทับอยู่ไหม"/>
                                    <Button x:Name="BtnWuDrivers" Content="โหลดไดรเวอร์พื้นฐานอัตโนมัติ (ปลอดภัย)" Style="{StaticResource PrimaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ให้ Windows Update โหลดไดรเวอร์พื้นฐานที่ผ่านรับรอง (LAN/Wi-Fi/เสียง/Bluetooth) มาติดตั้งให้ครบ ไม่ชนกัน"/>
                                    <Button x:Name="BtnAutoVendor" Content="เปิดหน้าโหลดไดรเวอร์ค่ายแท้ (NV/AMD/Intel)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ตรวจค่ายการ์ดจอ/CPU แล้วเปิดหน้าโหลดจากผู้ผลิตโดยตรง (NVIDIA App / AMD / Intel)"/>
                                    <Button x:Name="BtnBackupDrv" Content="สำรองไดรเวอร์เก็บไว้ที่ Desktop" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="แบ็กอัปไดรเวอร์ทั้งหมดในเครื่องไปที่ Desktop\Driver_Backup กันกรณีลง Windows ใหม่แล้วไม่มีเน็ต/Wi-Fi หาย"/>
                                    <Button x:Name="BtnLockWu" Content="กัน Windows แอบทับไดรเวอร์การ์ดจอ" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="หยุดไม่ให้ Windows Update แอบถอยเวอร์ชันไดรเวอร์การ์ดจอทีหลัง (ยังอัปเดตความปลอดภัย Windows ปกติ)"/>
                                    <Button x:Name="BtnUnlockWu" Content="เปิดให้ Windows อัปเดตไดรเวอร์ตามเดิม" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ปลดล็อกให้ Windows Update กลับมาโหลดไดรเวอร์ได้ตามปกติ"/>
                                    <Button x:Name="BtnInstSdio" Content="ลง SDIO (หาไดรเวอร์ลึก)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ติดตั้ง Snappy Driver Installer Origin ฟรี ไม่มีโฆษณา ใช้หาไดรเวอร์รุ่นเก่าหรือหายาก"/>
                                    <Button x:Name="BtnGpuQuickReset" Content="รีเซ็ตการ์ดจอ + ล้างแคชภาพ (ไว ไม่ต้องรีบูต)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="รีสตาร์ทไดรเวอร์การ์ดจอและล้าง Shader Cache แก้อาการภาพค้างหรือเกมกระตุกหลังอัปเดต"/>
                                    <Button x:Name="BtnGpuDeepClean" Style="{StaticResource DangerBtn}" Margin="0,0,8,0"
                                            ToolTip="ลง/เปิด DDU และตั้งบูตเข้า Safe Mode เพื่อล้างไดรเวอร์การ์ดจอเก่าออกให้เกลี้ยง (ต้องใส่ PIN)">
                                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                            <Path Width="13" Height="13" Stretch="Uniform" Margin="0,0,7,0" VerticalAlignment="Center"
                                                  Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.8"
                                                  StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                                  Data="M 5,11 H 19 V 20 H 5 Z M 8,11 V 7 A 4,4 0 0 1 16,7 V 11"/>
                                            <TextBlock Text="ล้างไดรเวอร์การ์ดจอเก่าให้เกลี้ยง (DDU)" VerticalAlignment="Center"/>
                                        </StackPanel>
                                    </Button>
                                    <Button x:Name="BtnExitSafeMode" Content="ออกจาก Safe Mode กลับเข้า Windows ปกติ" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="กดเมื่อล้าง DDU ใน Safe Mode เสร็จแล้วต้องการให้เครื่องบูตกลับ Windows โหมดปกติ"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="โปรแกรมปรับไฟ RGB &amp; ซอฟต์แวร์เมนบอร์ด" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <Border Background="#FFFBEB" BorderBrush="#FDE68A" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                                    <TextBlock Text="คำแนะนำ: ควรเลือกใช้โปรแกรมปรับไฟ RGB แค่ตัวเดียว ห้ามลงหลายค่ายซ้อนกันเพราะอาจแย่งคุม RAM จนคอมค้างหรือเสียงช็อต" FontSize="12" Foreground="#92400E" TextWrapping="Wrap"/>
                                </Border>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnOpenRgb" Content="ลง OpenRGB (แนะนำ - เบาเครื่อง)" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"
                                            ToolTip="คุมไฟ RGB ทุกชิ้นในโปรแกรมเดียว กินสเปกน้อย ไม่มีโฆษณา และไม่ทำให้เสียงช็อต"/>
                                    <Button x:Name="BtnSignalRgb" Content="ลง SignalRGB (เอฟเฟกต์ไฟสวย)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ซิงก์เอฟเฟกต์ไฟวิ่งข้ามค่าย (คีย์บอร์ด + RAM + การ์ดจอ)"/>
                                    <Button x:Name="BtnNvClean" Content="ลง NVCleanstall (ไดรเวอร์ NVIDIA สะอาด)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ติดตั้งไดรเวอร์ NVIDIA เฉพาะส่วนที่จำเป็น ตัดของแถมออกให้เครื่องลื่นขึ้น"/>
                                    <Button x:Name="BtnMbSoftware" Content="เปิดหน้าโหลดโปรแกรมเมนบอร์ดแท้" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="เช็กยี่ห้อเมนบอร์ดแล้วเปิดเว็บโหลดของค่ายแท้ (ASUS / MSI / GIGABYTE / ASRock)"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 4: Freeze, Audio & Gaming Fixes -->
                <ScrollViewer x:Name="PanelFreeze" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="แก้ค้าง เสียงช็อต ระบบ Windows &amp; ปัญหาเกม" FontSize="17" FontWeight="SemiBold" Foreground="{StaticResource TextPrimaryBrush}" Margin="0,0,0,12"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="แก้คอมค้าง กระตุก เสียงช็อต และซ่อม Windows" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="แก้ปัญหาภาพกระตุก เสียงแตก/ไมค์ช็อต โหลด Store ไม่ได้ เวลาเพี้ยน และซ่อมไฟล์ Windows" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnFreezeFull" Content="แก้ค้าง เสียงช็อต + ซ่อมไฟล์ Windows (ครบชุด)" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ปิดโหมดพักไฟ USB/PCIe/MPO + รีสตาร์ทเสียง + ซ่อมไฟล์ Windows (DISM/SFC ใช้เวลา 5-15 นาที) + เก็บ Log"/>
                                    <Button x:Name="BtnFreezeQuick" Content="แก้ค้าง เสียงช็อตแบบไว (5 วินาที)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="แก้เฉพาะค่าพลังงาน, MPO, Fast Startup และรีสตาร์ทเสียงแบบรวดเร็ว ไม่ต้องรอซ่อมไฟล์ Windows"/>
                                    <Button x:Name="BtnAudioReset" Content="รีเซ็ตระบบเสียงและไมโครโฟน" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="รีสตาร์ทระบบเสียง Windows ใหม่ แล้วเปิดหน้าตั้งค่าลำโพง/ไมค์ขึ้นมาให้เช็กทันที"/>
                                    <Button x:Name="BtnFixStore" Content="ซ่อม Microsoft Store โหลดไม่ได้" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ล้างแคช Store (wsreset) และซ่อมแอป Microsoft Store เวลากดโหลดเกมหรือแอปแล้วค้าง"/>
                                    <Button x:Name="BtnSyncTime" Content="ปรับเวลาเครื่องให้ตรง (แก้เข้าเว็บ/เกมไม่ได้)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ตั้งเวลาไทย (UTC+7) และซิงก์เวลาให้ตรง แก้ปัญหาเว็บขึ้นไม่ปลอดภัย, Discord/Steam หลุด หรือระบบกันโกงเด้ง"/>
                                    <Button x:Name="BtnFreezeDiag" Content="เก็บไฟล์ Log อาการค้างไว้หน้า Desktop" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="ดึงข้อมูลสเปกและ Error ค้าง/การ์ดจอ/SSD ไว้ใน Desktop\PC_Freeze_Diag.txt โดยไม่แก้ค่าในเครื่อง"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="แก้ปัญหาเกมโดยเฉพาะ (เปิดไม่ขึ้น / FPS ตก / จอกระตุก)" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="แก้เปิดเกมขึ้นขาดไฟล์ .dll, FPS ดรอปจากอัดหน้าจอ, กระตุกตอนสตรีม หรือเกมสลับไปใช้การ์ดจอออนบอร์ด" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnGameRuntimes" Content="แก้เปิดเกมไม่ได้ / ขาดไฟล์ .dll (ลงไฟล์เสริมเกมครบ)" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ติดตั้ง DirectX + Visual C++ (x64/x86) + .NET 8 ครบชุด แก้ปัญหาเปิดเกมแล้วเด้งถามหาไฟล์ .dll"/>
                                    <Button x:Name="BtnGameGpuReset" Content="รีเซ็ตการ์ดจอ + ล้างแคชเกม (แก้ FPS ตก)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ล้างแคชการ์ดจอ (Shader Cache) และรีสตาร์ทไดรเวอร์การ์ดจอ แก้เกมกระตุกช่วงเข้าแมตช์"/>
                                    <Button x:Name="BtnDisableGameDvr" Content="ปิดตัวอัดหน้าจอเกมเบื้องหลัง (Game DVR)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ปิดระบบอัดคลิปเกมอัตโนมัติของ Windows ช่วยให้ FPS นิ่งขึ้นและลดอาการหน่วง"/>
                                    <Button x:Name="BtnToggleHags" Content="สลับโหมดเร่งการ์ดจอ (HAGS) แก้เกม/OBS กระตุก" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="กดสลับเปิด/ปิด GPU Scheduling: ปิดเพื่อแก้เกมเก่า/OBS กระตุก หรือเปิดเพื่อใช้ DLSS Frame Gen (มีผลหลังรีสตาร์ท)"/>
                                    <Button x:Name="BtnOpenGraphics" Content="ตั้งค่าบังคับให้เกมใช้การ์ดจอแยก" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="เปิดหน้าตั้งค่า Graphics ของ Windows เพื่อเลือกให้เกมรันบนการ์ดจอแยก High Performance"/>
                                    <Button x:Name="BtnGameCheckVal" Content="เช็กพร้อมเล่น Valorant / TPM" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="เช็ก UEFI, Secure Boot และ TPM 2.0 สำหรับเกมที่มีระบบกันโกง Vanguard"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 5: Health & Stress Test -->
                <ScrollViewer x:Name="PanelHealth" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="เช็กสเปก &amp; เทสต์เครื่อง" FontSize="17" FontWeight="SemiBold" Foreground="{StaticResource TextPrimaryBrush}" Margin="0,0,0,12"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ตรวจสุขภาพเครื่องและทดสอบความเร็วอัตโนมัติ" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="เช็กสุขภาพ/อุณหภูมิ SSD, ประวัติจอฟ้า และทดสอบความเร็วพื้นฐานของเครื่อง" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnHealthReport" Content="สร้างรายงานสเปก + สุขภาพ SSD + จอฟ้า" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"
                                            ToolTip="สร้างไฟล์ PC_Health_Report.txt หน้า Desktop รวมสเปก RAM แยกแถว, สุขภาพ/อุณหภูมิ SSD, แบต และ Error จอฟ้า"/>
                                    <Button x:Name="BtnQuickBench" Content="เทสต์ความเร็ว CPU / RAM / SSD อัตโนมัติ" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="รันตัวเทสต์มาตรฐานของ Windows (1-2 นาที) เพื่อดูคะแนน CPU, RAM และสปีดไดรฟ์ C:"/>
                                    <Button x:Name="BtnChkdsk" Content="สแกนซ่อมไฟล์ไดรฟ์ C: (ปลอดภัย ไม่ต้องรีบูต)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ตรวจความสมบูรณ์ของไฟล์ระบบบนไดรฟ์ C: โดยไม่ต้องปิดเครื่อง"/>
                                    <Button x:Name="BtnMdsched" Content="เปิดตัวเช็ก RAM ของ Windows" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="เปิดตัวทดสอบ RAM ในตัว Windows (สามารถเลือก Restart เพื่อเช็ก RAM อย่างละเอียดก่อนเข้า Windows ได้)"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,2">
                                    <TextBlock Text="ติดตั้งโปรแกรมเทสต์หนักระดับช่าง (ต้องต่อเน็ต)" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                    <Button x:Name="BtnStressAll" Content="ติดตั้งครบทั้ง 5 ตัว" Style="{StaticResource CompactPrimaryBtn}" DockPanel.Dock="Right" HorizontalAlignment="Right"
                                            ToolTip="ติดตั้งโปรแกรมเทสต์ครบชุด (OCCT + HWiNFO64 + CrystalDiskInfo + CrystalDiskMark + FurMark 2) รวดเดียว"/>
                                </DockPanel>
                                <TextBlock Text="ใช้ทดสอบภาระหนักเพื่อจับอาการดับ รีสตาร์ทเอง การ์ดจอร้อน หรือ RAM/PSU ไม่เสถียร" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,8"/>
                                <UniformGrid x:Name="PanelStressTools" Columns="2"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>
            </Grid>
        </Grid>

        <!-- Bottom Activity Log -->
        <Border Grid.Row="3" Background="{StaticResource BgSurfaceBrush}" BorderBrush="{StaticResource BorderSubtleBrush}" BorderThickness="0,1,0,0" Padding="14,8">
            <Grid>
                <Grid.RowDefinitions>
                    <RowDefinition Height="Auto"/>
                    <RowDefinition Height="*"/>
                </Grid.RowDefinitions>
                <DockPanel Grid.Row="0" Margin="0,0,0,5">
                    <TextBlock Text="บันทึกการทำงาน (Activity Log)" FontSize="12" FontWeight="SemiBold" Foreground="{StaticResource TextSecondaryBrush}" VerticalAlignment="Center"/>
                    <Button x:Name="BtnClearLog" Content="ล้าง Log" Style="{StaticResource CompactSecondaryBtn}" DockPanel.Dock="Right" HorizontalAlignment="Right"
                            ToolTip="ล้างข้อความในช่องบันทึกการทำงานด้านล่าง"/>
                </DockPanel>
                <TextBox x:Name="TxtLog" Grid.Row="1" IsReadOnly="True" VerticalScrollBarVisibility="Auto" HorizontalScrollBarVisibility="Auto" TextWrapping="Wrap" Background="{StaticResource BgAppBrush}" BorderBrush="{StaticResource BorderSubtleBrush}" Foreground="{StaticResource TextPrimaryBrush}" FontFamily="Consolas, Segoe UI" FontSize="12" Padding="8,6"/>
            </Grid>
        </Border>
    </Grid>
</Window>
'@

$Window = [Windows.Markup.XamlReader]::Parse($XAML)
try {
    $Window.Icon = New-AppIcon
} catch {
    # Fallback cleanly if icon rendering fails on stripped OS
}

# Locate controls
$TxtAppTitle = $Window.FindName('TxtAppTitle')
$TxtVersionBadge = $Window.FindName('TxtVersionBadge')
$TxtModeBadge = $Window.FindName('TxtModeBadge')
$TxtSysSummary = $Window.FindName('TxtSysSummary')
$PanelAlertPills = $Window.FindName('PanelAlertPills')
$BtnManual = $Window.FindName('BtnManual')
$BtnRefreshSummary = $Window.FindName('BtnRefreshSummary')
$BtnRevertAll = $Window.FindName('BtnRevertAll')
$RunCreditPrefix = $Window.FindName('RunCreditPrefix')
$RunCreditBrand = $Window.FindName('RunCreditBrand')
$TxtLog = $Window.FindName('TxtLog')

$NavSetup = $Window.FindName('NavSetup')
$NavAdmin = $Window.FindName('NavAdmin')
$NavDriver = $Window.FindName('NavDriver')
$NavFreeze = $Window.FindName('NavFreeze')
$NavHealth = $Window.FindName('NavHealth')

$PanelSetup = $Window.FindName('PanelSetup')
$PanelAdmin = $Window.FindName('PanelAdmin')
$PanelDriver = $Window.FindName('PanelDriver')
$PanelFreeze = $Window.FindName('PanelFreeze')
$PanelHealth = $Window.FindName('PanelHealth')

$TxtAppTitle.Text = $Config.appName
$Window.Title = $Config.appName
$TxtVersionBadge.Text = "v$($Config.version)"
$TxtModeBadge.Text = $Mode
if ($Config.creditPrefix) { $RunCreditPrefix.Text = $Config.creditPrefix }
if ($Config.creditBrand) { $RunCreditBrand.Text = $Config.creditBrand }

$script:RestorePointCreated = $false

function Write-AppLog {
    param([string]$Message)
    $ts = (Get-Date).ToString('HH:mm:ss')
    $TxtLog.AppendText("[$ts] $Message`r`n")
    $TxtLog.ScrollToEnd()
}

function Show-ManualDialog {
    [string]$manualXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="คู่มือการใช้งาน iHC WinTools Utility"
        Width="660" Height="580" MinWidth="540" MinHeight="460"
        WindowStartupLocation="CenterOwner"
        UseLayoutRounding="True" SnapsToDevicePixels="True"
        Background="#F8FAFC" Foreground="#0F172A"
        FontFamily="Segoe UI, Leelawadee UI" FontSize="13">
    <Grid>
        <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
        </Grid.RowDefinitions>

        <Border Grid.Row="0" Background="#FFFFFF" BorderBrush="#E2E8F0" BorderThickness="0,0,0,1" Padding="18,12">
            <StackPanel>
                <TextBlock x:Name="TxtManualHeader" Text="คู่มือการใช้งาน iHC WinTools Utility v1.6.1" FontSize="16" FontWeight="Bold" Foreground="#0F172A"/>
                <TextBlock Text="สรุปวิธีใช้งานแต่ละหมวด แบบสั้น กระชับ อ่านจบใน 1 นาที" FontSize="12" Foreground="#475569"/>
            </StackPanel>
        </Border>

        <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" Padding="18,14">
            <StackPanel>
                <Border Background="#FFFFFF" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,12">
                    <StackPanel>
                        <TextBlock Text="1. สรุป 5 เมนูด้านซ้าย (เอาไว้ทำอะไรบ้าง)" FontWeight="Bold" Foreground="#0067C0" Margin="0,0,0,6"/>
                        <TextBlock TextWrapping="Wrap" LineHeight="20" Foreground="#1E293B">
                            • ตั้งค่าหลังลง Windows: ตั้งภาษาไทย, ปุ่ม ~, เวลาไทย, โชว์ไอคอน 4 ตัว, ปิดโฆษณา และลงโปรแกรมพื้นฐาน (Chrome, LINE, Discord, UltraViewer, RustDesk, Malwarebytes)&#x0a;• แอดมิน &amp; แก้เคสด่วน: Copy สเปก 1 คลิก, เช็ก Valorant/TPM, แก้เน็ต/Proxy, ล้างขยะ C:, ทางลัดหน้าต่างช่าง และเตรียมล้างเครื่องรีเซ็ต Windows&#x0a;• ไดรเวอร์ &amp; ปรับไฟ RGB: เช็กของขาด, โหลดผ่าน Windows Update, กัน WU ทับไดรเวอร์, ล้างไดรเวอร์การ์ดจอ DDU และลงโปรแกรมปรับไฟ RGB (ควรใช้แค่ตัวเดียว)&#x0a;• แก้ค้าง เสียงช็อต &amp; เกม: ปิดพักไฟ/MPO, ซ่อมไฟล์ Windows, รีเซ็ตเสียง, ซ่อม Store, ซิงก์เวลา และลงไฟล์เสริมเกม DirectX/VC++/.NET&#x0a;• เช็กสเปก &amp; เทสต์เครื่อง: ออกรายงานสุขภาพ SSD/จอฟ้า, เทสต์เร็ว CPU/RAM/SSD และลงโปรแกรมเทสต์หนัก (OCCT / HWiNFO64 / FurMark 2)
                        </TextBlock>
                    </StackPanel>
                </Border>

                <Border Background="#FFFFFF" BorderBrush="#FCA5A5" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,12">
                    <StackPanel>
                        <TextBlock Text="2. วิธีใช้ &quot;ล้างเครื่องรีเซ็ต Windows ระยะไกล&quot; (อยู่ในแท็บ แอดมิน &amp; แก้เคสด่วน)" FontWeight="Bold" Foreground="#B91C1C" Margin="0,0,0,6"/>
                        <TextBlock TextWrapping="Wrap" LineHeight="20" Foreground="#1E293B">
                            1) ย้ำให้ลูกค้าสำรองไฟล์งาน/รูปสำคัญออกก่อน (เพราะข้อมูลในเครื่องจะถูกลบทั้งหมด)&#x0a;2) ติ๊กเลือกให้ตั้งค่าหลังลง Windows หรือลง UltraViewer/RustDesk อัตโนมัติหลังเข้าหน้าจอใหม่ (ต้องต่อสาย LAN)&#x0a;3) กดปุ่ม &quot;ล้างเครื่องรีเซ็ต Windows (ข้ามหน้าตั้งค่า)&quot; -&gt; กรอก PIN (ค่าเริ่มต้น 1234) -&gt; กดยืนยัน&#x0a;4) โปรแกรมจะเช็ก WinRE และ BitLocker ให้อัตโนมัติ (ถ้าเครื่องทำไม่ได้จะหยุดแจ้งเตือนทันที) แล้วเปิดหน้า Reset this PC ให้ลูกค้ากด 3 ขั้น:&#x0a;    -&gt; Remove everything (ลบทั้งหมด) -&gt; Local reinstall -&gt; Reset&#x0a;5) เสร็จแล้วเครื่องจะข้ามหน้าเลือกประเทศและข้ามใส่เมล เข้าผู้ใช้ชื่อ User (ไม่มีรหัส) ให้เองทันที&#x0a;* ถ้ากดเตรียมไว้แล้วเปลี่ยนใจไม่รีเซ็ต ให้กดปุ่ม &quot;ยกเลิกการเตรียมล้างเครื่อง (ถ้าเปลี่ยนใจ)&quot; เพื่อลบไฟล์ที่ฝากไว้
                        </TextBlock>
                    </StackPanel>
                </Border>

                <Border Background="#FFFFFF" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="8" Padding="14" Margin="0,0,0,12">
                    <StackPanel>
                        <TextBlock Text="3. ปุ่ม &quot;ยกเลิกการตั้งค่าที่ปรับไป&quot; ด้านซ้ายล่างทำอะไรบ้าง?" FontWeight="Bold" Foreground="#0F172A" Margin="0,0,0,6"/>
                        <TextBlock TextWrapping="Wrap" LineHeight="20" Foreground="#1E293B">
                            ปุ่มนี้ไม่ใช่การล้างเครื่อง ไม่ลบไฟล์งาน ไม่ลบโปรแกรม และไม่ลบภาษาไทย!&#x0a;แต่จะคืนค่าการตั้งค่า 6 อย่างกลับเป็นค่าเดิมของ Windows เท่านั้น:&#x0a;• แผนพลังงานกลับเป็น Balanced + เปิดพักไฟ USB/PCIe&#x0a;• เปิด Fast Startup และคืนค่า MPO&#x0a;• คืนค่าความเร็วเมาส์และ Sticky Keys&#x0a;• เปิด Widget, Bing Search และ OneDrive เปิดเองตอนเปิดเครื่อง&#x0a;• คืนค่าการเด้งถาม Yes/No ของ UAC&#x0a;• ซ่อนไอคอน This PC/Control Panel, ซ่อนนามสกุลไฟล์ และคืนค่าลูกศรไอคอนหน้าจอ&#x0a;* หากเผลอกดไป แค่ไปแท็บแรกแล้วกด &quot;เริ่มตั้งค่าตามที่เลือก&quot; ทุกอย่างก็กลับมาเหมือนเดิมใน 5 วินาทีครับ
                        </TextBlock>
                    </StackPanel>
                </Border>

                <Border Background="#FFFFFF" BorderBrush="#E2E8F0" BorderThickness="1" CornerRadius="8" Padding="14">
                    <StackPanel>
                        <TextBlock Text="4. รหัส PIN และทริกสำคัญสำหรับทีมแอดมิน" FontWeight="Bold" Foreground="#0F172A" Margin="0,0,0,6"/>
                        <TextBlock TextWrapping="Wrap" LineHeight="20" Foreground="#1E293B">
                            • รหัส PIN ปัจจุบัน: 1234 (ใช้เฉพาะ 3 ปุ่มเสี่ยง: ยกเลิกการตั้งค่าที่ปรับไป, ล้างไดรเวอร์ DDU, ล้างเครื่องรีเซ็ต Windows)&#x0a;• อยากเปลี่ยนรหัส PIN หรือเพิ่มโปรแกรม/ลิงก์: แก้ไฟล์ app/config.json บน GitHub แล้ว Push ได้เลย&#x0a;• เวลาส่งให้ทีมหรือลูกค้า: ส่งแค่ไฟล์ iHC_WinTools.cmd ไฟล์เดียว (บีบใส่ .zip ก่อนส่งทางแชท)
                        </TextBlock>
                    </StackPanel>
                </Border>
            </StackPanel>
        </ScrollViewer>

        <Border Grid.Row="2" Background="#FFFFFF" BorderBrush="#E2E8F0" BorderThickness="0,1,0,0" Padding="18,10">
            <Button x:Name="BtnCloseManual" Content="ปิดหน้าต่าง" IsDefault="True" IsCancel="True" HorizontalAlignment="Right" Padding="18,6" Background="#0067C0" Foreground="#FFFFFF" BorderThickness="0" FontWeight="SemiBold" Cursor="Hand"/>
        </Border>
    </Grid>
</Window>
'@
    $dlg = [Windows.Markup.XamlReader]::Parse($manualXaml)
    $dlg.Owner = $Window
    $dlg.Title = "คู่มือการใช้งาน $($Config.appName)"
    $dlg.FindName('TxtManualHeader').Text = "คู่มือการใช้งาน $($Config.appName) v$($Config.version)"
    $null = $dlg.ShowDialog()
}

$BtnManual.Add_Click({ Show-ManualDialog })

function Add-AlertPill {
    param(
        [string]$Text,
        [string]$BgHex = '#FFFBEB',
        [string]$BorderHex = '#FDE68A',
        [string]$FgHex = '#92400E'
    )
    $bd = New-Object System.Windows.Controls.Border
    $bd.Background = $BgHex
    $bd.BorderBrush = $BorderHex
    $bd.BorderThickness = '1'
    $bd.CornerRadius = '4'
    $bd.Padding = '8,2'
    $bd.Margin = '0,1,6,1'
    $tb = New-Object System.Windows.Controls.TextBlock
    $tb.Text = $Text
    $tb.FontSize = 11.5
    $tb.FontWeight = 'SemiBold'
    $tb.Foreground = $FgHex
    $bd.Child = $tb
    $null = $PanelAlertPills.Children.Add($bd)
}

function Update-StartupSummary {
    try {
        $os = Get-CimInstance Win32_OperatingSystem
        $lic = Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ErrorAction SilentlyContinue | Select-Object -First 1
        $licText = if ($lic -and $lic.LicenseStatus -eq 1) { 'Activated' } else { 'ยังไม่ Activate' }
        $diskC = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'" -ErrorAction SilentlyContinue
        $freeGB = if ($diskC) { [math]::Round($diskC.FreeSpace / 1GB, 1) } else { 0 }

        $TxtSysSummary.Text = "$($env:COMPUTERNAME)  |  $($os.Caption) (Build $($os.BuildNumber))  |  $licText  |  C: ว่าง $freeGB GB"
        $PanelAlertPills.Children.Clear()

        $warnings = 0
        if ($diskC -and $freeGB -lt 15) {
            Add-AlertPill -Text "C: ว่างน้อย ($freeGB GB)"
            $warnings++
        }
        $dmpCount = 0
        if (Test-Path 'C:\Windows\Minidump') {
            $dmpCount = @(Get-ChildItem 'C:\Windows\Minidump\*.dmp' -ErrorAction SilentlyContinue).Count
        }
        if ($dmpCount -gt 0) {
            Add-AlertPill -Text "พบ Minidump จอฟ้า ($dmpCount)" -BgHex '#FEF2F2' -BorderHex '#FCA5A5' -FgHex '#991B1B'
            $warnings++
        }
        $errCount = @(Get-CimInstance Win32_PnPEntity -ErrorAction SilentlyContinue | Where-Object { $_.ConfigManagerErrorCode -ne 0 }).Count
        if ($errCount -gt 0) {
            Add-AlertPill -Text "ขาดไดรเวอร์ ($errCount)"
            $warnings++
        }
        $sbState = try { Confirm-SecureBootUEFI } catch { $null }
        if ($sbState -ne $true) {
            Add-AlertPill -Text "Secure Boot ปิด"
            $warnings++
        }
        if ($warnings -eq 0) {
            Add-AlertPill -Text 'สถานะเบื้องต้นปกติ' -BgHex '#ECFDF3' -BorderHex '#ABEFC6' -FgHex '#065F46'
        }
    } catch {
        $TxtSysSummary.Text = "$($env:COMPUTERNAME) | ตรวจสอบสภาพเครื่องไม่สำเร็จ"
    }
}

$BtnRefreshSummary.Add_Click({
    Update-StartupSummary
    Write-AppLog "รีเฟรชแถบสภาพเครื่องเรียบร้อย"
})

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

function Get-RustDeskInstallScript {
    return @'
Write-Host '[RustDesk] Fetching latest release version from GitHub...' -ForegroundColor Cyan
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $req = [System.Net.HttpWebRequest]::Create('https://github.com/rustdesk/rustdesk/releases/latest')
    $req.AllowAutoRedirect = $false
    $req.UserAgent = 'iHC-WinTools'
    $resp = $req.GetResponse()
    $loc = $resp.Headers['Location']
    $resp.Close()
    if ($loc -match '/tag/v?([^/\s]+)$') {
        $ver = $Matches[1]
        $dlUrl = "https://github.com/rustdesk/rustdesk/releases/download/$ver/rustdesk-$ver-x86_64.exe"
        $exePath = Join-Path $env:TEMP "rustdesk-$ver-x86_64.exe"
        Write-Host "[RustDesk] Downloading v$ver..." -ForegroundColor Cyan
        $wc = New-Object System.Net.WebClient
        $wc.Headers.Add('User-Agent', 'iHC-WinTools')
        $wc.DownloadFile($dlUrl, $exePath)
        Write-Host '[RustDesk] Installing silently...' -ForegroundColor Cyan
        Start-Process -FilePath $exePath -ArgumentList '--silent-install' -Wait
        Write-Host '[RustDesk] Installed!' -ForegroundColor Green
    } else {
        throw 'Cannot parse RustDesk release tag.'
    }
} catch {
    Write-Host "[RustDesk] Auto-install failed: $($_.Exception.Message). Opening download page..." -ForegroundColor Yellow
    Start-Process 'https://github.com/rustdesk/rustdesk/releases/latest'
}
'@
}

function Install-WingetPackageBatch {
    param(
        [string]$Title,
        [array]$Packages
    )
    if ($Packages.Count -eq 0) {
        [System.Windows.MessageBox]::Show("กรุณาเลือกอย่างน้อย 1 โปรแกรม", $Config.appName, 'OK', 'Information') | Out-Null
        return
    }
    $needsWinget = @($Packages | Where-Object { $_.source -ne 'rustdesk-latest' }).Count -gt 0
    if ($needsWinget -and -not (Test-WingetAvailable)) { return }

    $lines = @()
    foreach ($p in $Packages) {
        if ($p.source -eq 'rustdesk-latest') {
            $lines += (Get-RustDeskInstallScript)
        } else {
            $src = if ($p.source) { $p.source } else { 'winget' }
            $lines += "Write-Host '[Winget] Installing $($p.name)...' -ForegroundColor Cyan"
            $lines += "winget install --exact --id '$($p.id)' --source '$src' --accept-package-agreements --accept-source-agreements --silent"
        }
    }
    Write-AppLog "เปิดหน้าต่างติดตั้งโปรแกรม: $Title ($($Packages.Count) รายการ)"
    Start-ConsoleTask -Title $Title -ScriptBody ($lines -join "`r`n")
}

function Invoke-SafeRestorePoint {
    param([switch]$ForcePrompt)
    if ($script:RestorePointCreated -and -not $ForcePrompt) { return }
    Write-AppLog "กำลังสร้างจุดสำรองระบบ (System Restore Point)..."
    try {
        Enable-ComputerRestore -Drive "$($env:SystemDrive)\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description 'iHC WinTools Utility Auto-Backup' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop
        $script:RestorePointCreated = $true
        Write-AppLog "สร้างจุดสำรองระบบสำเร็จ (iHC WinTools Utility Auto-Backup)"
    } catch {
        $script:RestorePointCreated = $true
        Write-AppLog "ข้ามการสร้างจุดสำรองระบบ (อาจเพิ่งสร้างไปภายใน 24 ชม. หรือ System Restore ถูกปิดไว้: $($_.Exception.Message))"
    }
}

function Show-AdminPinDialog {
    param([string]$ActionTitle = 'ดำเนินการรายการที่มีความเสี่ยง')
    [string]$pinXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="ยืนยันรหัส PIN"
        Width="380" Height="205"
        ResizeMode="NoResize" WindowStyle="ToolWindow"
        WindowStartupLocation="CenterOwner"
        UseLayoutRounding="True" SnapsToDevicePixels="True"
        Background="#FFFFFF" Foreground="#0F172A"
        FontFamily="Segoe UI, Leelawadee UI" FontSize="13">
    <StackPanel Margin="18">
        <TextBlock x:Name="TxtPrompt" Text="กรอกรหัส PIN เพื่อยืนยัน" FontWeight="SemiBold" TextWrapping="Wrap" Margin="0,0,0,10"/>
        <PasswordBox x:Name="PwdPin" Padding="8,6" FontSize="14" Margin="0,0,0,14"/>
        <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
            <Button x:Name="BtnCancel" Content="ยกเลิก" IsCancel="True" Padding="14,6" Margin="0,0,8,0" Background="#FFFFFF" BorderBrush="#CBD5E1" BorderThickness="1"/>
            <Button x:Name="BtnOk" Content="ยืนยัน" IsDefault="True" Padding="16,6" Background="#0067C0" Foreground="#FFFFFF" BorderThickness="0" FontWeight="SemiBold"/>
        </StackPanel>
    </StackPanel>
</Window>
'@
    $dlg = [Windows.Markup.XamlReader]::Parse($pinXaml)
    $dlg.Owner = $Window
    $dlg.FindName('TxtPrompt').Text = "กรอกรหัส PIN เพื่อยืนยัน: $ActionTitle"
    $pwd = $dlg.FindName('PwdPin')
    $btnOk = $dlg.FindName('BtnOk')
    $script:PinAccepted = $false

    $btnOk.Add_Click({
        $expected = if ($Config.adminPin) { [string]$Config.adminPin } else { '1234' }
        if ($pwd.Password -eq $expected) {
            $script:PinAccepted = $true
            $dlg.DialogResult = $true
            $dlg.Close()
        } else {
            [System.Windows.MessageBox]::Show("รหัส PIN ไม่ถูกต้อง", $Config.appName, 'OK', 'Warning') | Out-Null
            $pwd.Clear()
            $null = $pwd.Focus()
        }
    })

    $null = $pwd.Focus()
    $null = $dlg.ShowDialog()
    return $script:PinAccepted
}

function Set-ActiveNav {
    param([string]$TabName)
    $navMap = @{
        Setup  = @{ Btn = $NavSetup;  Panel = $PanelSetup }
        Admin  = @{ Btn = $NavAdmin;  Panel = $PanelAdmin }
        Driver = @{ Btn = $NavDriver; Panel = $PanelDriver }
        Freeze = @{ Btn = $NavFreeze; Panel = $PanelFreeze }
        Health = @{ Btn = $NavHealth; Panel = $PanelHealth }
    }
    foreach ($key in $navMap.Keys) {
        $item = $navMap[$key]
        if ($key -eq $TabName) {
            $item.Panel.Visibility = 'Visible'
            $item.Btn.Tag = 'Active'
        } else {
            $item.Panel.Visibility = 'Collapsed'
            $item.Btn.Tag = ''
        }
    }
}

$NavSetup.Add_Click({ Set-ActiveNav 'Setup' })
$NavAdmin.Add_Click({ Set-ActiveNav 'Admin' })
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
    $cb.ToolTip = if ($app.source -eq 'rustdesk-latest') { "ดาวน์โหลดและติดตั้ง $($app.name) เวอร์ชันล่าสุดจาก GitHub ของผู้พัฒนา" } else { "ติดตั้ง $($app.name) ผ่าน Winget ($($app.id))" }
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
    Install-WingetPackageBatch -Title 'iHC WinTools Utility - Install Apps' -Packages $selected
})

# Populate Stress Tools Buttons from config.json
$StressTipMap = @{
    'OCBase.OCCT.Personal'            = 'เทสต์หนัก CPU / RAM / การ์ดจอ / VRAM / PSU ครบในตัวเดียว (เปิดเทสต์ 10-15 นาทีจับอาการดับ/ค้างแม่นสุด)'
    'REALiX.HWiNFO'                   = 'ดูอุณหภูมิ ไฟเลี้ยง (12V/5V/3.3V) และความเร็วทุกชิ้นแบบเรียลไทม์'
    'CrystalDewWorld.CrystalDiskInfo' = 'เช็กสุขภาพ SSD/HDD (%) และอุณหภูมิดิสก์'
    'CrystalDewWorld.CrystalDiskMark' = 'ทดสอบความเร็วอ่าน/เขียนของ SSD/HDD เทียบสเปกโรงงาน'
    'Geeks3D.FurMark.2'               = 'ทดสอบความเสถียรและความร้อนสูงสุดของการ์ดจอ'
}
$PanelStressTools = $Window.FindName('PanelStressTools')
$stressIdx = 0
foreach ($tool in $Config.stressTools) {
    $btn = New-Object System.Windows.Controls.Button
    $btn.Content = $tool.name
    $btn.Style = $Window.Resources['SecondaryBtn']
    $rightMargin = if ($stressIdx % 2 -eq 0) { 8 } else { 0 }
    $btn.Margin = "0,0,$rightMargin,8"
    $btn.Tag = $tool
    if ($StressTipMap.ContainsKey($tool.id)) {
        $btn.ToolTip = $StressTipMap[$tool.id]
    }
    $btn.Add_Click({
        param($sender, $e)
        $t = $sender.Tag
        Install-WingetPackageBatch -Title "Install $($t.name)" -Packages @($t)
    })
    $null = $PanelStressTools.Children.Add($btn)
    $stressIdx++
}

$Window.FindName('BtnStressAll').Add_Click({
    Install-WingetPackageBatch -Title 'iHC WinTools Utility - Install Stress Test Tools' -Packages @($Config.stressTools)
})

# Reset Prep Helpers (AutoApply Unattend.xml & PostReset.ps1)
function New-AutoApplyUnattendXml {
    param(
        [string]$UiLang = 'en-US',
        [bool]$IncludeFirstLogon = $true
    )
    $firstLogonBlock = ''
    if ($IncludeFirstLogon) {
        $firstLogonBlock = @'
      <FirstLogonCommands>
        <SynchronousCommand wcm:action="add">
          <Order>1</Order>
          <Description>iHC WinTools Utility Post-Reset Setup</Description>
          <CommandLine>powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Normal -File C:\ProgramData\iHC_WinTools\PostReset.ps1</CommandLine>
          <RequiresUserInput>false</RequiresUserInput>
        </SynchronousCommand>
      </FirstLogonCommands>
'@
    }
    return @"
<?xml version="1.0" encoding="utf-8"?>
<unattend xmlns="urn:schemas-microsoft-com:unattend" xmlns:wcm="http://schemas.microsoft.com/WMIConfig/2002/State">
  <settings pass="oobeSystem">
    <component name="Microsoft-Windows-International-Core" processorArchitecture="amd64" publicKeyToken="31bf3856ad364e35" language="neutral" versionScope="nonSxS">
      <InputLocale>0409:00000409;041e:0000041e</InputLocale>
      <SystemLocale>th-TH</SystemLocale>
      <UILanguage>$UiLang</UILanguage>
      <UserLocale>th-TH</UserLocale>
    </component>
    <component name="Microsoft-Windows-Shell-Setup" processorArchitecture="amd64" publicKeyToken="31bf3856ad364e35" language="neutral" versionScope="nonSxS">
      <TimeZone>SE Asia Standard Time</TimeZone>
      <OOBE>
        <HideEULAPage>true</HideEULAPage>
        <HideLocalAccountScreen>true</HideLocalAccountScreen>
        <HideOEMRegistrationScreen>true</HideOEMRegistrationScreen>
        <HideOnlineAccountScreens>true</HideOnlineAccountScreens>
        <HideWirelessSetupInOOBE>true</HideWirelessSetupInOOBE>
        <ProtectYourPC>3</ProtectYourPC>
        <SkipMachineOOBE>true</SkipMachineOOBE>
        <SkipUserOOBE>true</SkipUserOOBE>
      </OOBE>
      <UserAccounts>
        <LocalAccounts>
          <LocalAccount wcm:action="add">
            <Password>
              <Value></Value>
              <PlainText>true</PlainText>
            </Password>
            <Description>Local Admin</Description>
            <DisplayName>User</DisplayName>
            <Group>Administrators</Group>
            <Name>User</Name>
          </LocalAccount>
        </LocalAccounts>
      </UserAccounts>
      <AutoLogon>
        <Password>
          <Value></Value>
          <PlainText>true</PlainText>
        </Password>
        <Enabled>true</Enabled>
        <LogonCount>1</LogonCount>
        <Username>User</Username>
      </AutoLogon>
$firstLogonBlock
    </component>
  </settings>
</unattend>
"@
}

function New-PostResetScript {
    param(
        [bool]$DoSetup = $true,
        [bool]$DoUltraViewer = $false,
        [bool]$DoRustDesk = $false
    )
    $setupFlag = if ($DoSetup) { '$true' } else { '$false' }
    $uvFlag = if ($DoUltraViewer) { '$true' } else { '$false' }
    $rdFlag = if ($DoRustDesk) { '$true' } else { '$false' }

    $body = @'
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$LogFile = 'C:\Users\Public\Desktop\iHC_PostReset_Log.txt'
function Log($m) {
    $line = "[$((Get-Date).ToString('HH:mm:ss'))] $m"
    Write-Host $line
    Add-Content -Path $LogFile -Value $line -Encoding UTF8
}

Log '=== iHC WinTools Utility Post-Reset Auto Setup ==='
'@
    $body += "`r`n`$DoSetup = $setupFlag`r`n`$DoUltraViewer = $uvFlag`r`n`$DoRustDesk = $rdFlag`r`n"
    $body += @'
if ($DoSetup) {
    Log 'Applying Language, ~ key, Thailand Region (BE), Timezone UTC+7...'
    try {
        $l = Get-WinUserLanguageList
        if (-not ($l | Where-Object LanguageTag -eq 'en-US')) { $l.Add('en-US') }
        if (-not ($l | Where-Object LanguageTag -eq 'th-TH')) { $l.Add('th-TH') }
        Set-WinUserLanguageList $l -Force
        Set-WinHomeLocation -GeoId 227
        Set-Culture th-TH
        Set-WinSystemLocale -SystemLocale th-TH
    } catch { Log "Locale note: $($_.Exception.Message)" }

    $toggle = 'HKCU:\Keyboard Layout\Toggle'
    if (-not (Test-Path $toggle)) { New-Item -Path $toggle -Force | Out-Null }
    Set-ItemProperty -Path $toggle -Name 'Language Hotkey' -Value '4' -Type String
    Set-ItemProperty -Path $toggle -Name 'Hotkey' -Value '4' -Type String
    Set-ItemProperty -Path $toggle -Name 'Layout Hotkey' -Value '3' -Type String
    & tzutil /s 'SE Asia Standard Time' | Out-Null
    & net start w32time 2>$null | Out-Null
    & w32tm /resync /force 2>$null | Out-Null

    Log 'Applying Desktop Icons, File Extensions, This PC...'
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
    Set-ItemProperty -Path $advKey -Name 'Start_IrisRecommendations' -Value 0 -Type DWord
    Set-ItemProperty -Path $advKey -Name 'TaskbarDa' -Value 0 -Type DWord

    Log 'Applying Performance, MPO, Fast Startup, Clean UI & UAC Never Notify...'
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

    Set-ItemProperty -Path 'HKCU:\Control Panel\Mouse' -Name 'MouseSpeed' -Value '0' -Type String
    Set-ItemProperty -Path 'HKCU:\Control Panel\Mouse' -Name 'MouseThreshold1' -Value '0' -Type String
    Set-ItemProperty -Path 'HKCU:\Control Panel\Mouse' -Name 'MouseThreshold2' -Value '0' -Type String
    Set-ItemProperty -Path 'HKCU:\Control Panel\Accessibility\StickyKeys' -Name 'Flags' -Value '506' -Type String
    $polExp = 'HKCU:\Software\Policies\Microsoft\Windows\Explorer'
    if (-not (Test-Path $polExp)) { New-Item -Path $polExp -Force | Out-Null }
    Set-ItemProperty -Path $polExp -Name 'DisableSearchBoxSuggestions' -Value 1 -Type DWord
    $dsh = 'HKLM:\SOFTWARE\Policies\Microsoft\Dsh'
    if (-not (Test-Path $dsh)) { New-Item -Path $dsh -Force | Out-Null }
    Set-ItemProperty -Path $dsh -Name 'AllowNewsAndInterests' -Value 0 -Type DWord
    Remove-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name 'OneDrive' -ErrorAction SilentlyContinue

    $uacKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
    Set-ItemProperty -Path $uacKey -Name 'ConsentPromptBehaviorAdmin' -Value 0 -Type DWord
    Set-ItemProperty -Path $uacKey -Name 'PromptOnSecureDesktop' -Value 0 -Type DWord
    Set-ItemProperty -Path $uacKey -Name 'EnableLUA' -Value 1 -Type DWord
}

if ($DoUltraViewer) {
    Log 'Installing UltraViewer via Winget...'
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        winget install --exact --id 'DucFabulous.UltraViewer' --source winget --accept-package-agreements --accept-source-agreements --silent
    } else { Log 'Winget not ready yet; skip UltraViewer.' }
}

if ($DoRustDesk) {
    Log 'Installing RustDesk latest...'
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $req = [System.Net.HttpWebRequest]::Create('https://github.com/rustdesk/rustdesk/releases/latest')
        $req.AllowAutoRedirect = $false
        $req.UserAgent = 'iHC-WinTools'
        $resp = $req.GetResponse(); $loc = $resp.Headers['Location']; $resp.Close()
        if ($loc -match '/tag/v?([^/\s]+)$') {
            $ver = $Matches[1]
            $exePath = Join-Path $env:TEMP "rustdesk-$ver-x86_64.exe"
            $wc = New-Object System.Net.WebClient
            $wc.Headers.Add('User-Agent', 'iHC-WinTools')
            $wc.DownloadFile("https://github.com/rustdesk/rustdesk/releases/download/$ver/rustdesk-$ver-x86_64.exe", $exePath)
            Start-Process -FilePath $exePath -ArgumentList '--silent-install' -Wait
            Log "RustDesk v$ver installed."
        }
    } catch { Log "RustDesk install skipped: $($_.Exception.Message)" }
}

Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Process explorer.exe

Log 'Cleaning up temporary post-reset scripts...'
Remove-Item -Path 'C:\Windows\Panther\Unattend.xml' -Force -ErrorAction SilentlyContinue
Remove-Item -Path 'C:\Recovery\AutoApply\iHC_WinTools.marker' -Force -ErrorAction SilentlyContinue
Remove-Item -Path 'C:\ProgramData\iHC_WinTools' -Recurse -Force -ErrorAction SilentlyContinue
Log 'Done!'
'@
    return $body
}

# Shared Helpers
function Invoke-CopySpecSummary {
    try {
        $os = Get-CimInstance Win32_OperatingSystem
        $mb = Get-CimInstance Win32_BaseBoard | Select-Object -First 1
        $bios = Get-CimInstance Win32_BIOS | Select-Object -First 1
        $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
        $rams = @(Get-CimInstance Win32_PhysicalMemory)
        $ramTotalGB = [math]::Round((($rams | Measure-Object Capacity -Sum).Sum / 1GB), 0)
        $ramSpeeds = ($rams | ForEach-Object { "$([math]::Round($_.Capacity/1GB,0))GB@$($_.ConfiguredClockSpeed)MHz" }) -join ' + '
        $gpus = @(Get-CimInstance Win32_VideoController | ForEach-Object { "$($_.Name) (Drv: $($_.DriverVersion))" })
        $disks = @(Get-PhysicalDisk | ForEach-Object {
            $rc = $_ | Get-StorageReliabilityCounter -ErrorAction SilentlyContinue
            $tStr = if ($rc -and $rc.Temperature) { " / $($rc.Temperature)C" } else { '' }
            "$($_.FriendlyName) ($([math]::Round($_.Size/1GB,0))GB | $($_.HealthStatus)$tStr)"
        })
        $lic = Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ErrorAction SilentlyContinue | Select-Object -First 1
        $licStatus = if ($lic -and $lic.LicenseStatus -eq 1) { 'Activated' } else { 'ยังไม่ Activate' }

        $summary = @(
            "=== สรุปสเปกเครื่อง ($($env:COMPUTERNAME)) ==="
            "OS: $($os.Caption) (Build $($os.BuildNumber)) | License: $licStatus"
            "MB: $($mb.Manufacturer) $($mb.Product) (BIOS: $($bios.SMBIOSBIOSVersion))"
            "CPU: $($cpu.Name)"
            "RAM: ${ramTotalGB}GB ($ramSpeeds)"
            "GPU: $($gpus -join ' | ')"
            "Disk: $($disks -join ' | ')"
        ) -join "`r`n"

        [System.Windows.Clipboard]::SetText($summary)
        Write-AppLog "คัดลอกสรุปสเปกลง Clipboard เรียบร้อย (พร้อม Ctrl+V ส่งแชท)"
        [System.Windows.MessageBox]::Show("คัดลอกสรุปสเปกลง Clipboard แล้ว (กด Ctrl+V แปะในแชทได้เลย)`n`n$summary", $Config.appName, 'OK', 'Information') | Out-Null
    } catch {
        Write-AppLog "ดึงสเปกไม่สำเร็จ: $($_.Exception.Message)"
        [System.Windows.MessageBox]::Show($_.Exception.Message, $Config.appName, 'OK', 'Error') | Out-Null
    }
}

function Invoke-CheckValorantReady {
    $lines = @()
    $sbState = try { Confirm-SecureBootUEFI } catch { $null }
    if ($sbState -eq $true) {
        $lines += "[PASS] UEFI & Secure Boot: เปิดอยู่ (พร้อมเล่น Valorant)"
    } elseif ($sbState -eq $false) {
        $lines += "[WARN] UEFI เปิดอยู่ แต่ Secure Boot ปิดอยู่ (ต้องเปิดใน BIOS)"
    } else {
        $lines += "[WARN] ไม่พบ Secure Boot / ใช้ Legacy BIOS (ต้องใช้ UEFI + GPT + Secure Boot)"
    }

    $tpm = Get-CimInstance -Namespace 'root\cimv2\security\microsofttpm' -ClassName Win32_Tpm -ErrorAction SilentlyContinue
    if ($tpm -and $tpm.IsEnabled_InitialValue -and $tpm.IsActivated_InitialValue) {
        $lines += "[PASS] TPM: เปิดใช้งานแล้ว (Spec: $($tpm.SpecVersion))"
    } else {
        $lines += "[WARN] TPM: ปิดอยู่หรือไม่พบ (ต้องเปิด fTPM / PTT ใน BIOS)"
    }

    $hvci = Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity' -Name 'Enabled' -ErrorAction SilentlyContinue
    if ($hvci -and $hvci.Enabled -eq 1) {
        $lines += "[INFO] Memory Integrity (HVCI): เปิดอยู่"
    } else {
        $lines += "[INFO] Memory Integrity (HVCI): ปิดอยู่ (Windows 11 บางกรณีเกมอาจขอให้เปิด)"
    }

    $lic = Get-CimInstance SoftwareLicensingProduct -Filter "ApplicationID='55c92734-d682-4d71-983e-d6ec3f16059f' AND PartialProductKey IS NOT NULL" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($lic -and $lic.LicenseStatus -eq 1) {
        $lines += "[PASS] Windows License: Activated"
    } else {
        $lines += "[WARN] Windows License: ยังไม่ Activate"
    }

    Write-AppLog "=== ผลตรวจความพร้อม Valorant / System ==="
    foreach ($l in $lines) { Write-AppLog $l }
    [System.Windows.MessageBox]::Show(($lines -join "`n"), "ผลเช็ก Valorant / Secure Boot / TPM", 'OK', 'Information') | Out-Null
}

function Invoke-CleanFolders {
    param([string[]]$Folders)
    $freedBytes = 0L
    foreach ($dir in $Folders) {
        if (Test-Path -LiteralPath $dir) {
            $items = Get-ChildItem -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
            foreach ($it in $items) {
                if (-not $it.PSIsContainer) {
                    $sz = $it.Length
                    try {
                        Remove-Item -LiteralPath $it.FullName -Force -ErrorAction Stop
                        $freedBytes += $sz
                    } catch {
                        # Skip locked files in use
                    }
                }
            }
        }
    }
    return [math]::Round(($freedBytes / 1MB), 1)
}

function Invoke-GpuQuickReset {
    Write-AppLog "กำลังล้าง GPU Shader Cache และรีสตาร์ทไดรเวอร์การ์ดจอ..."
    $shaderDirs = @(
        (Join-Path $env:LOCALAPPDATA 'D3DSCache'),
        (Join-Path $env:LOCALAPPDATA 'NVIDIA\DXCache'),
        (Join-Path $env:LOCALAPPDATA 'NVIDIA\GLCache'),
        (Join-Path $env:LOCALAPPDATA 'AMD\DxCache')
    )
    $mb = Invoke-CleanFolders -Folders $shaderDirs
    $gpus = @(Get-CimInstance Win32_VideoController | Where-Object { $_.PNPDeviceID })
    foreach ($g in $gpus) {
        try {
            & pnputil /restart-device "$($g.PNPDeviceID)" 2>&1 | Out-Null
            Write-AppLog "รีสตาร์ทไดรเวอร์ GPU: $($g.Name)"
        } catch {
            Write-AppLog "ข้ามการรีสตาร์ท $($g.Name): $($_.Exception.Message)"
        }
    }
    Write-AppLog "ล้าง Shader Cache ($mb MB) และรีเซ็ตการ์ดจอเรียบร้อย"
    [System.Windows.MessageBox]::Show("ล้างแคชการ์ดจอ ($mb MB) และรีสตาร์ทไดรเวอร์การ์ดจอเรียบร้อยครับ", $Config.appName, 'OK', 'Information') | Out-Null
}

function Invoke-RefreshExplorer {
    Write-AppLog "กำลังรีสตาร์ทหน้าจอ Explorer..."
    Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Process explorer.exe
}

$script:BlankShortcutIcoPath = 'C:\Windows\iHC_BlankShortcut.ico'
$script:ShellIconsRegPath = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Shell Icons'

function New-BlankIconFile {
    param([string]$Path = $script:BlankShortcutIcoPath)
    $bytes = New-Object byte[] 4286
    # ICONDIR (6 bytes): reserved=0, type=1 (ICO), count=1
    $bytes[2] = 1
    $bytes[4] = 1
    # ICONDIRENTRY (16 bytes): 32x32, 32bpp, size=4264 (0x10A8), offset=22 (0x16)
    $bytes[6]  = 32
    $bytes[7]  = 32
    $bytes[10] = 1
    $bytes[12] = 32
    $bytes[14] = 0xA8
    $bytes[15] = 0x10
    $bytes[18] = 22
    # BITMAPINFOHEADER (40 bytes at offset 22): biSize=40, biWidth=32, biHeight=64, biPlanes=1, biBitCount=32, biSizeImage=4224 (0x1080)
    $bytes[22] = 40
    $bytes[26] = 32
    $bytes[30] = 64
    $bytes[34] = 1
    $bytes[36] = 32
    $bytes[42] = 0x80
    $bytes[43] = 0x10
    # XOR mask (4096 bytes at offset 62..4157) = all 0x00 (transparent)
    # AND mask (128 bytes at offset 4158..4285) = all 0xFF (transparent)
    for ($i = 4158; $i -lt 4286; $i++) { $bytes[$i] = 0xFF }
    [System.IO.File]::WriteAllBytes($Path, $bytes)
}

function Test-ShortcutArrowRemoved {
    $prop = Get-ItemProperty -Path $script:ShellIconsRegPath -Name '29' -ErrorAction SilentlyContinue
    return ($null -ne $prop -and -not [string]::IsNullOrWhiteSpace($prop.'29'))
}

function Invoke-RefreshIconCache {
    Write-AppLog "กำลังล้าง Icon Cache และรีสตาร์ทหน้าจอ Explorer..."
    Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 600
    $icDir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Explorer'
    if (Test-Path -LiteralPath $icDir) {
        Get-ChildItem -LiteralPath $icDir -Filter 'iconcache*.db' -Force -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
    }
    $legacyCache = Join-Path $env:LOCALAPPDATA 'IconCache.db'
    if (Test-Path -LiteralPath $legacyCache) {
        Remove-Item -LiteralPath $legacyCache -Force -ErrorAction SilentlyContinue
    }
    Start-Process explorer.exe
    Start-Sleep -Milliseconds 500
    if (Get-Command ie4uinit.exe -ErrorAction SilentlyContinue) {
        & ie4uinit.exe -show 2>$null | Out-Null
    }
}

function Set-ShortcutArrowHidden {
    param([bool]$Hide = $true)
    if ($Hide) {
        Write-AppLog "กำลังสร้างไอคอนโปร่งใสและลบลูกศรไอคอนหน้าจอ..."
        New-BlankIconFile -Path $script:BlankShortcutIcoPath
        if (-not (Test-Path $script:ShellIconsRegPath)) {
            New-Item -Path $script:ShellIconsRegPath -Force | Out-Null
        }
        Set-ItemProperty -Path $script:ShellIconsRegPath -Name '29' -Value $script:BlankShortcutIcoPath -Type String
    } else {
        Write-AppLog "กำลังคืนค่าลูกศรไอคอนหน้าจอกลับเป็นค่าเดิม..."
        if (Test-Path $script:ShellIconsRegPath) {
            Remove-ItemProperty -Path $script:ShellIconsRegPath -Name '29' -ErrorAction SilentlyContinue
        }
        if (Test-Path -LiteralPath $script:BlankShortcutIcoPath) {
            Remove-Item -LiteralPath $script:BlankShortcutIcoPath -Force -ErrorAction SilentlyContinue
        }
    }
}

function Update-ShortcutArrowButton {
    $btn = $Window.FindName('BtnToggleShortcutArrow')
    if (-not $btn) { return }
    if (Test-ShortcutArrowRemoved) {
        $btn.Content = 'คืนค่าลูกศรไอคอนหน้าจอ'
    } else {
        $btn.Content = 'ลบลูกศรไอคอนหน้าจอ'
    }
}

function Invoke-SyncBangkokTime {
    Write-AppLog "กำลังตั้งโซนเวลาไทย (UTC+7) และซิงก์เวลาให้ตรง..."
    & tzutil /s "SE Asia Standard Time" | Out-Null
    & net start w32time 2>$null | Out-Null
    & w32tm /resync /force 2>&1 | Out-Null
    Write-AppLog "ซิงก์เวลาปัจจุบันเรียบร้อย: $((Get-Date).ToString('dd/MM/yyyy HH:mm:ss'))"
}

function Apply-LanguageAndRegion {
    Write-AppLog "ตั้งค่าภาษาไทย/EN, ปุ่มตัวหนอน (~), เวลาไทย และภาษาไทยโปรแกรมเก่า..."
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

    Invoke-SyncBangkokTime
}

function Apply-DesktopAndExplorer {
    Write-AppLog "ตั้งค่าโชว์ไอคอนหน้าจอ 4 ตัว, โชว์นามสกุลไฟล์ และเปิด This PC..."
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
    Write-AppLog "ตั้งค่าพลังงาน, ปิดพักไฟ USB/PCIe, ปิด Fast Startup, ปิด MPO และรีเซ็ตตัวจับเวลา..."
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
        Write-AppLog "ปิดเร่งความเร็วเมาส์, Sticky Keys, โฆษณา Start/Bing, Widget และ OneDrive เปิดเอง..."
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
    Write-AppLog "ตั้งค่าปิดแจ้งเตือนถาม Yes/No ของ UAC..."
    $uacKey = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
    Set-ItemProperty -Path $uacKey -Name 'ConsentPromptBehaviorAdmin' -Value 0 -Type DWord
    Set-ItemProperty -Path $uacKey -Name 'PromptOnSecureDesktop' -Value 0 -Type DWord
    Set-ItemProperty -Path $uacKey -Name 'EnableLUA' -Value 1 -Type DWord
}

function Export-FreezeDiagLog {
    $log = Join-Path $env:USERPROFILE 'Desktop\PC_Freeze_Diag.txt'
    Write-AppLog "กำลังรวบรวมข้อมูลอาการค้างไปที่ $log ..."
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

# Panel 1 (Post-Install Setup) Actions
$Window.FindName('BtnApplySetup').Add_Click({
    $ans = [System.Windows.MessageBox]::Show("ระบบจะสร้างจุดสำรอง (Restore Point) ให้ก่อน แล้วเริ่มตั้งค่าหัวข้อที่เลือก`n`nต้องการดำเนินการต่อหรือไม่?", $Config.appName, 'YesNo', 'Question')
    if ($ans -ne 'Yes') { return }

    try {
        Invoke-SafeRestorePoint
        $needExplorer = $false
        $needIconCache = $false
        if ($Window.FindName('ChkLang').IsChecked) { Apply-LanguageAndRegion }
        if ($Window.FindName('ChkDesktop').IsChecked) { Apply-DesktopAndExplorer; $needExplorer = $true }
        if ($Window.FindName('ChkNoArrow').IsChecked) { Set-ShortcutArrowHidden -Hide $true; $needIconCache = $true }
        if ($Window.FindName('ChkPerf').IsChecked) { Apply-FreezeAndPowerTweaks -FullCleanUi $true; $needExplorer = $true }
        if ($Window.FindName('ChkUAC').IsChecked) { Apply-UacNeverNotify }
        if ($needIconCache) { Invoke-RefreshIconCache } elseif ($needExplorer) { Invoke-RefreshExplorer }
        Update-ShortcutArrowButton
        Update-StartupSummary
        Write-AppLog "ตั้งค่าตามที่เลือกเสร็จสมบูรณ์! กรุณารีสตาร์ทเครื่อง 1 ครั้ง"
        [System.Windows.MessageBox]::Show("ตั้งค่าเรียบร้อยแล้ว! กรุณารีสตาร์ทเครื่อง 1 ครั้งเพื่อให้ปุ่ม ~ และภาษาไทยทำงานครบ", $Config.appName, 'OK', 'Information') | Out-Null
    } catch {
        Write-AppLog "เกิดข้อผิดพลาด: $($_.Exception.Message)"
        [System.Windows.MessageBox]::Show($_.Exception.Message, $Config.appName, 'OK', 'Error') | Out-Null
    }
})

$Window.FindName('BtnToggleShortcutArrow').Add_Click({
    try {
        $isRemoved = Test-ShortcutArrowRemoved
        Invoke-SafeRestorePoint
        if ($isRemoved) {
            Set-ShortcutArrowHidden -Hide $false
            Invoke-RefreshIconCache
            Update-ShortcutArrowButton
            Write-AppLog "คืนค่าลูกศรไอคอนหน้าจอเรียบร้อยแล้ว"
            [System.Windows.MessageBox]::Show("คืนค่าลูกศรไอคอนหน้าจอกลับเป็นค่าเดิมเรียบร้อยครับ", $Config.appName, 'OK', 'Information') | Out-Null
        } else {
            Set-ShortcutArrowHidden -Hide $true
            Invoke-RefreshIconCache
            Update-ShortcutArrowButton
            Write-AppLog "ลบลูกศรไอคอนหน้าจอเรียบร้อยแล้ว"
            [System.Windows.MessageBox]::Show("ลบลูกศรตรงมุมไอคอนหน้าจอเรียบร้อยครับ (กดปุ่มเดิมอีกครั้งเพื่อคืนค่าได้ตลอด)", $Config.appName, 'OK', 'Information') | Out-Null
        }
    } catch {
        Write-AppLog "สลับสถานะลูกศรไอคอนไม่สำเร็จ: $($_.Exception.Message)"
        [System.Windows.MessageBox]::Show($_.Exception.Message, $Config.appName, 'OK', 'Error') | Out-Null
    }
})

$Window.FindName('BtnRestartExplorer').Add_Click({
    Invoke-RefreshExplorer
})

# Panel 2 (Admin Support) Actions
$Window.FindName('BtnCopySpec').Add_Click({ Invoke-CopySpecSummary })
$Window.FindName('BtnCheckValorant').Add_Click({ Invoke-CheckValorantReady })
$Window.FindName('BtnCreateRestore').Add_Click({
    Invoke-SafeRestorePoint -ForcePrompt
    [System.Windows.MessageBox]::Show("ดำเนินการสร้างจุดสำรองระบบเสร็จสิ้น (ดูผลในช่อง Log ด้านล่าง)", $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.FindName('BtnNetReset').Add_Click({
    $ans = [System.Windows.MessageBox]::Show("ระบบจะล้าง DNS, รีเซ็ตการเชื่อมต่อเน็ต และปิด Proxy ทั้งหมด (อาจทำให้รีโมทหลุดชั่วคราว และต้องรีสตาร์ทเครื่อง 1 ครั้ง)`n`nต้องการดำเนินการต่อหรือไม่?", $Config.appName, 'YesNo', 'Warning')
    if ($ans -ne 'Yes') { return }
    Invoke-SafeRestorePoint
    Write-AppLog "กำลังล้าง DNS, รีเซ็ตเน็ต และปิด Proxy (WinINET + WinHTTP)..."
    & ipconfig /flushdns 2>&1 | Out-Null
    & netsh winsock reset 2>&1 | Out-Null
    & netsh int ip reset 2>&1 | Out-Null
    & netsh winhttp reset proxy 2>&1 | Out-Null
    $inet = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
    Set-ItemProperty -Path $inet -Name 'ProxyEnable' -Value 0 -Type DWord -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $inet -Name 'ProxyServer' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $inet -Name 'AutoConfigURL' -ErrorAction SilentlyContinue
    Write-AppLog "รีเซ็ตเน็ตและ Proxy เรียบร้อย กรุณารีสตาร์ทเครื่อง 1 ครั้ง"
    [System.Windows.MessageBox]::Show("แก้เน็ตและล้าง Proxy เรียบร้อย! กรุณารีสตาร์ทเครื่อง 1 ครั้ง", $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.FindName('BtnPingTest').Add_Click({
    $script = @'
Write-Host '=== Active IPv4 & DNS ===' -ForegroundColor Cyan
Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway } | Select-Object InterfaceAlias, @{N='IPv4';E={$_.IPv4Address.IPAddress}}, @{N='Gateway';E={$_.IPv4DefaultGateway.NextHop}}, @{N='DNS';E={$_.DNSServer.ServerAddresses -join ', '}} | Format-List
Write-Host '=== Ping Test (Google 8.8.8.8) ===' -ForegroundColor Cyan
ping -n 6 8.8.8.8
Write-Host '=== Ping Test (Cloudflare 1.1.1.1) ===' -ForegroundColor Cyan
ping -n 6 1.1.1.1
'@
    Write-AppLog "เปิดหน้าต่างเช็ก IP และทดสอบ Ping..."
    Start-ConsoleTask -Title 'Network IP & Ping Test' -ScriptBody $script
})

$Window.FindName('BtnCleanTemp').Add_Click({
    Write-AppLog "กำลังล้างไฟล์ขยะปลอดภัย (Temp + Shader Cache)..."
    $mb = Invoke-CleanFolders -Folders @(
        $env:TEMP,
        'C:\Windows\Temp',
        (Join-Path $env:LOCALAPPDATA 'D3DSCache'),
        (Join-Path $env:LOCALAPPDATA 'NVIDIA\DXCache'),
        (Join-Path $env:LOCALAPPDATA 'NVIDIA\GLCache'),
        (Join-Path $env:LOCALAPPDATA 'AMD\DxCache')
    )
    Update-StartupSummary
    Write-AppLog "ล้างไฟล์ขยะเรียบร้อย คืนพื้นที่ได้ประมาณ $mb MB"
    [System.Windows.MessageBox]::Show("ล้างไฟล์ขยะเรียบร้อย (ได้พื้นที่คืนประมาณ $mb MB ไม่ลบไฟล์งาน)", $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.FindName('BtnInstUltraViewer').Add_Click({
    Install-WingetPackageBatch -Title 'Install UltraViewer' -Packages @([PSCustomObject]@{ id = 'DucFabulous.UltraViewer'; source = 'winget'; name = 'UltraViewer' })
})

$Window.FindName('BtnOpenRustDesk').Add_Click({
    Install-WingetPackageBatch -Title 'Install RustDesk Latest' -Packages @([PSCustomObject]@{ id = 'RustDesk.Direct'; source = 'rustdesk-latest'; name = 'RustDesk' })
})

$Window.FindName('BtnOpenWinUpdate').Add_Click({
    Write-AppLog "เปิดหน้า Windows Update..."
    Start-Process 'ms-settings:windowsupdate'
})

$Window.FindName('BtnOpenRel').Add_Click({ Write-AppLog "เปิด Reliability Monitor..."; Start-Process perfmon.exe -ArgumentList '/rel' })
$Window.FindName('BtnOpenSound').Add_Click({ Write-AppLog "เปิด Sound Classic..."; Start-Process control.exe -ArgumentList 'mmsys.cpl' })
$Window.FindName('BtnOpenDevMgmt').Add_Click({ Write-AppLog "เปิด Device Manager..."; Start-Process devmgmt.msc })
$Window.FindName('BtnOpenDiskMgmt').Add_Click({ Write-AppLog "เปิด Disk Management..."; Start-Process diskmgmt.msc })
$Window.FindName('BtnOpenNcpa').Add_Click({ Write-AppLog "เปิด Network Adapters..."; Start-Process control.exe -ArgumentList 'ncpa.cpl' })
$Window.FindName('BtnOpenTaskMgr').Add_Click({ Write-AppLog "เปิด Task Manager..."; Start-Process taskmgr.exe })

# Reset Windows Prep Actions
$Window.FindName('BtnPrepReset').Add_Click({
    if (-not (Show-AdminPinDialog -ActionTitle 'ล้างเครื่องรีเซ็ต Windows (ลบข้อมูลทั้งหมด)')) { return }

    $warnAns = [System.Windows.MessageBox]::Show(
        "[คำเตือนสำคัญ] การล้างเครื่องรีเซ็ต Windows จะลบไฟล์ รูปภาพ และโปรแกรมทั้งหมดในเครื่องอย่างถาวร!`n`n" +
        "หลังรีเซ็ตจะข้ามหน้าเลือกประเทศ/ใส่เมล และเข้าชื่อผู้ใช้ 'User' (ไม่มีรหัสผ่าน)`n`n" +
        "ยืนยันว่าลูกค้าสำรองข้อมูลสำคัญแล้ว และต้องการทำต่อใช่หรือไม่?",
        $Config.appName, 'YesNo', 'Warning')
    if ($warnAns -ne 'Yes') { return }

    # Pre-check 1: WinRE Status
    $reInfo = (& reagentc /info 2>&1) | Out-String
    if ($reInfo -notmatch 'Enabled') {
        Write-AppLog "[STOP] เครื่องนี้ปิด WinRE หรือไม่มีพาร์ติชันกู้คืน"
        [System.Windows.MessageBox]::Show(
            "เครื่องนี้ไม่สามารถใช้รีเซ็ตอัตโนมัติได้ เนื่องจากระบบกู้คืน Windows (WinRE) ถูกปิดอยู่หรือไม่มีพาร์ติชันกู้คืน`n`nต้องใช้วิธีลง Windows ผ่านแฟลชไดรฟ์แทนครับ",
            $Config.appName, 'OK', 'Error') | Out-Null
        return
    }

    # Pre-check 2: BitLocker Status on C:
    $bl = Get-BitLockerVolume -MountPoint 'C:' -ErrorAction SilentlyContinue
    $blOn = ($bl -and $bl.ProtectionStatus -eq 'On')
    if (-not $blOn) {
        $bde = (& manage-bde -status C: 2>&1) | Out-String
        if ($bde -match 'Protection On|Protection Status:\s+On') { $blOn = $true }
    }
    if ($blOn) {
        $blAns = [System.Windows.MessageBox]::Show(
            "[แจ้งเตือน BitLocker] ไดรฟ์ C: เปิดล็อกรหัส BitLocker อยู่!`n`nหากไม่มีรหัส BitLocker Recovery Key 48 หลัก เครื่องอาจติดล็อกหลังรีเซ็ตได้`n`nคุณมีรหัส BitLocker Recovery Key แล้วและต้องการทำต่อหรือไม่?",
            $Config.appName, 'YesNo', 'Warning')
        if ($blAns -ne 'Yes') {
            Write-AppLog "ยกเลิกการเตรียม Reset เนื่องจากพบ BitLocker เปิดอยู่"
            return
        }
    }

    # Pre-check 3: Existing OEM Unattend.xml
    $autoRoot = 'C:\Recovery\AutoApply'
    $markerPath = Join-Path $autoRoot 'iHC_WinTools.marker'
    $pantherDir = Join-Path $autoRoot 'Windows\Panther'
    $unattendPath = Join-Path $pantherDir 'Unattend.xml'
    if ((Test-Path -LiteralPath $unattendPath) -and -not (Test-Path -LiteralPath $markerPath)) {
        $oemAns = [System.Windows.MessageBox]::Show(
            "ตรวจพบไฟล์ตั้งค่าอัตโนมัติเดิมของโรงงาน/OEM ในเครื่อง`n`nต้องการสำรองไฟล์เดิมเป็น .oem.bak แล้ววางไฟล์ของเราแทนหรือไม่?",
            $Config.appName, 'YesNo', 'Question')
        if ($oemAns -ne 'Yes') { return }
        Copy-Item -LiteralPath $unattendPath -Destination "$unattendPath.oem.bak" -Force
    }

    try {
        $doSetup = [bool]$Window.FindName('ChkResetAutoSetup').IsChecked
        $doUV = [bool]$Window.FindName('ChkResetUltraViewer').IsChecked
        $doRD = [bool]$Window.FindName('ChkResetRustDesk').IsChecked
        $needPostScript = ($doSetup -or $doUV -or $doRD)

        $curUi = (Get-UICulture).Name
        $uiLang = if ($curUi -in @('th-TH','en-US')) { $curUi } else { 'en-US' }

        $pubDeskDir = Join-Path $autoRoot 'Users\Public\Desktop'
        $progDataDir = Join-Path $autoRoot 'ProgramData\iHC_WinTools'
        New-Item -ItemType Directory -Path $pantherDir, $pubDeskDir, $progDataDir -Force | Out-Null

        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        $utf8Bom = New-Object System.Text.UTF8Encoding($true)

        $xmlContent = New-AutoApplyUnattendXml -UiLang $uiLang -IncludeFirstLogon $needPostScript
        [System.IO.File]::WriteAllText($unattendPath, $xmlContent, $utf8NoBom)

        if ($needPostScript) {
            $postPath = Join-Path $progDataDir 'PostReset.ps1'
            $postContent = New-PostResetScript -DoSetup $doSetup -DoUltraViewer $doUV -DoRustDesk $doRD
            [System.IO.File]::WriteAllText($postPath, $postContent, $utf8Bom)
        }

        $localCmd = Join-Path (Split-Path $BaseDir -Parent) 'iHC_WinTools.cmd'
        $destCmd = Join-Path $pubDeskDir 'iHC_WinTools.cmd'
        if (Test-Path -LiteralPath $localCmd) {
            Copy-Item -LiteralPath $localCmd -Destination $destCmd -Force
        } else {
            $onlineCmd = @(
                '@echo off'
                'setlocal'
                'title iHC WinTools Utility Launcher'
                'set "GITHUB_RAW_BASE=https://raw.githubusercontent.com/toeiclub96-ux/iHC-WinTools/main"'
                'net session >nul 2>&1'
                'if %errorlevel% neq 0 ('
                '    powershell -NoProfile -Command "Start-Process -FilePath ''cmd.exe'' -ArgumentList ''/c'', ([char]34 + ''%~f0'' + [char]34) -Verb RunAs"'
                '    exit /b 0'
                ')'
                'set "CACHE_DIR=%TEMP%\iHC_WinTools"'
                'if not exist "%CACHE_DIR%" mkdir "%CACHE_DIR%"'
                'powershell -NoProfile -Command "[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $wc = New-Object System.Net.WebClient; $wc.Encoding = [System.Text.Encoding]::UTF8; $cfg = $wc.DownloadString(''%GITHUB_RAW_BASE%/app/config.json''); $ps1 = $wc.DownloadString(''%GITHUB_RAW_BASE%/app/main.ps1''); $utf8Bom = New-Object System.Text.UTF8Encoding($true); [System.IO.File]::WriteAllText(''%CACHE_DIR%\config.json'', $cfg, $utf8Bom); [System.IO.File]::WriteAllText(''%CACHE_DIR%\main.ps1'', $ps1, $utf8Bom)"'
                'powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File "%CACHE_DIR%\main.ps1" -Mode Online -BaseDir "%CACHE_DIR%"'
            ) -join "`r`n"
            [System.IO.File]::WriteAllText($destCmd, $onlineCmd, [System.Text.Encoding]::ASCII)
        }

        [System.IO.File]::WriteAllText($markerPath, "Prepared: $(Get-Date)", $utf8NoBom)
        Write-AppLog "เตรียมไฟล์ AutoApply สำหรับรีเซ็ตข้ามหน้าตั้งค่าเรียบร้อย ($autoRoot)"

        [System.Windows.MessageBox]::Show(
            "เตรียมไฟล์เสร็จแล้ว! กำลังเปิดหน้าต่าง Reset this PC`n`n" +
            "ให้ลูกค้ากดตาม 3 ขั้นตอนนี้:`n" +
            "1. กด Remove everything (ลบทั้งหมด)`n" +
            "2. กด Local reinstall (เร็วกว่า) หรือ Cloud download`n" +
            "3. กด Next -> Reset แล้วรอเครื่องทำให้เองจนเข้าหน้า Desktop",
            $Config.appName, 'OK', 'Information') | Out-Null

        Start-Process 'systemreset.exe' -ArgumentList '-factoryreset'
    } catch {
        Write-AppLog "เตรียมไฟล์ Reset ไม่สำเร็จ: $($_.Exception.Message)"
        [System.Windows.MessageBox]::Show($_.Exception.Message, $Config.appName, 'OK', 'Error') | Out-Null
    }
})

$Window.FindName('BtnClearResetPrep').Add_Click({
    $autoRoot = 'C:\Recovery\AutoApply'
    $markerPath = Join-Path $autoRoot 'iHC_WinTools.marker'
    $unattendPath = Join-Path $autoRoot 'Windows\Panther\Unattend.xml'
    $oemBak = "$unattendPath.oem.bak"
    $destCmd = Join-Path $autoRoot 'Users\Public\Desktop\iHC_WinTools.cmd'
    $progDataDir = Join-Path $autoRoot 'ProgramData\iHC_WinTools'

    if (-not (Test-Path -LiteralPath $markerPath)) {
        Write-AppLog "ไม่พบไฟล์เตรียมล้างเครื่องค้างอยู่ในระบบ"
        [System.Windows.MessageBox]::Show("ไม่พบไฟล์เตรียมล้างเครื่องค้างอยู่ในเครื่องครับ", $Config.appName, 'OK', 'Information') | Out-Null
        return
    }

    Remove-Item -LiteralPath $unattendPath -Force -ErrorAction SilentlyContinue
    if (Test-Path -LiteralPath $oemBak) {
        Move-Item -LiteralPath $oemBak -Destination $unattendPath -Force -ErrorAction SilentlyContinue
    }
    Remove-Item -LiteralPath $destCmd -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $progDataDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $markerPath -Force -ErrorAction SilentlyContinue

    foreach ($d in @(
        (Join-Path $autoRoot 'Windows\Panther'),
        (Join-Path $autoRoot 'Windows'),
        (Join-Path $autoRoot 'Users\Public\Desktop'),
        (Join-Path $autoRoot 'Users\Public'),
        (Join-Path $autoRoot 'Users'),
        (Join-Path $autoRoot 'ProgramData')
    )) {
        if ((Test-Path -LiteralPath $d) -and @(Get-ChildItem -LiteralPath $d -Force -ErrorAction SilentlyContinue).Count -eq 0) {
            Remove-Item -LiteralPath $d -Force -ErrorAction SilentlyContinue
        }
    }

    Write-AppLog "ล้างไฟล์เตรียมรีเซ็ต (AutoApply) เรียบร้อยแล้ว"
    [System.Windows.MessageBox]::Show("ยกเลิกและลบไฟล์เตรียมล้างเครื่องเรียบร้อยแล้วครับ", $Config.appName, 'OK', 'Information') | Out-Null
})

# Panel 3 (Driver & RGB) Actions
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
        Write-AppLog "สถานะกัน Windows ทับไดรเวอร์: เปิดล็อกอยู่"
    } else {
        Write-AppLog "สถานะกัน Windows ทับไดรเวอร์: ไม่ได้ล็อก (ค่าเริ่มต้น)"
    }
})

$Window.FindName('BtnWuDrivers').Add_Click({
    $wuLock = Get-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -Name 'ExcludeWUDriversInQualityUpdate' -ErrorAction SilentlyContinue
    if ($wuLock -and $wuLock.ExcludeWUDriversInQualityUpdate -eq 1) {
        [System.Windows.MessageBox]::Show("ตอนนี้เปิด 'กัน Windows แอบทับไดรเวอร์' อยู่ กรุณากดปุ่ม 'เปิดให้ Windows อัปเดตไดรเวอร์ตามเดิม' ก่อนครับ", $Config.appName, 'OK', 'Warning') | Out-Null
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
    $ans = [System.Windows.MessageBox]::Show("เมื่อเปิดล็อกนี้ Windows Update จะหยุดอัปเดตไดรเวอร์อัตโนมัติ (ยังรับอัปเดตความปลอดภัยปกติ)`n`nต้องการเปิดล็อกหรือไม่?", $Config.appName, 'YesNo', 'Question')
    if ($ans -ne 'Yes') { return }
    Invoke-SafeRestorePoint
    $wuKey = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
    if (-not (Test-Path $wuKey)) { New-Item -Path $wuKey -Force | Out-Null }
    Set-ItemProperty -Path $wuKey -Name 'ExcludeWUDriversInQualityUpdate' -Value 1 -Type DWord
    Write-AppLog "เปิดกัน Windows แอบทับไดรเวอร์เรียบร้อย"
})

$Window.FindName('BtnUnlockWu').Add_Click({
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate' -Name 'ExcludeWUDriversInQualityUpdate' -ErrorAction SilentlyContinue
    Write-AppLog "ปลดล็อกให้ Windows Update อัปเดตไดรเวอร์ได้ตามเดิมแล้ว"
})

$Window.FindName('BtnBackupDrv').Add_Click({
    $bkDir = Join-Path $env:USERPROFILE 'Desktop\Driver_Backup'
    if (-not (Test-Path $bkDir)) { New-Item -ItemType Directory -Path $bkDir | Out-Null }
    Write-AppLog "กำลังสำรองไดรเวอร์ทั้งหมดไปที่ $bkDir ..."
    Start-ConsoleTask -Title 'Backup Installed Drivers' -ScriptBody "pnputil /export-driver * '$bkDir'"
})

$Window.FindName('BtnInstSdio').Add_Click({
    Install-WingetPackageBatch -Title 'Install SDIO' -Packages @([PSCustomObject]@{ id = $Config.driverTools.sdio; source = 'winget'; name = 'Snappy Driver Installer Origin' })
})

$Window.FindName('BtnGpuQuickReset').Add_Click({ Invoke-GpuQuickReset })

$Window.FindName('BtnGpuDeepClean').Add_Click({
    if (-not (Show-AdminPinDialog -ActionTitle 'ล้างไดรเวอร์การ์ดจอเก่าแบบ DDU (Safe Mode)')) { return }

    $dduExe = Get-ChildItem -Path (Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'), $env:ProgramFiles, ${env:ProgramFiles(x86)} -Filter 'Display Driver Uninstaller.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $dduExe) {
        $installAns = [System.Windows.MessageBox]::Show("ยังไม่พบโปรแกรม DDU ในเครื่อง ต้องการติดตั้ง Display Driver Uninstaller ผ่าน Winget ตอนนี้เลยไหม?", $Config.appName, 'YesNo', 'Question')
        if ($installAns -eq 'Yes') {
            Install-WingetPackageBatch -Title 'Install DDU' -Packages @([PSCustomObject]@{ id = $Config.driverTools.ddu; source = 'winget'; name = 'Display Driver Uninstaller (DDU)' })
        }
        return
    }

    $choice = [System.Windows.MessageBox]::Show("พบ DDU แล้ว!`n- กด [Yes] = ตั้งบูตเข้า Safe Mode แล้วรีสตาร์ทเครื่องทันที (ล้างเกลี้ยงสุด)`n  * หลังล้างเสร็จหากบูตวนเข้า Safe Mode ให้กดปุ่ม 'ออกจาก Safe Mode กลับเข้า Windows ปกติ'`n- กด [No] = เปิด DDU ทันทีโดยไม่รีบูต`n- กด [Cancel] = ยกเลิก", $Config.appName, 'YesNoCancel', 'Warning')
    if ($choice -eq 'Yes') {
        Invoke-SafeRestorePoint
        & bcdedit /set '{current}' safeboot minimal
        if ($LASTEXITCODE -eq 0) {
            Write-AppLog "ตั้งค่าเข้า Safe Mode เรียบร้อย กำลังรีสตาร์ทเครื่อง..."
            Start-Process shutdown.exe -ArgumentList '/r', '/t', '3'
        } else {
            Write-AppLog "ตั้งค่า Safe Mode ไม่สำเร็จ กรุณาลองเปิด DDU โดยตรง"
        }
    } elseif ($choice -eq 'No') {
        Write-AppLog "เปิดโปรแกรม DDU: $($dduExe.FullName)"
        Start-Process -FilePath $dduExe.FullName
    }
})

$Window.FindName('BtnExitSafeMode').Add_Click({
    & bcdedit /deletevalue '{current}' safeboot 2>&1 | Out-Null
    Write-AppLog "ลบค่าบูต Safe Mode ออกแล้ว (เครื่องจะกลับสู่ Windows ปกติในรอบถัดไป)"
    [System.Windows.MessageBox]::Show("ยกเลิก Safe Mode เรียบร้อยแล้ว! รีสตาร์ทเครื่องเพื่อกลับเข้า Windows ปกติได้เลย", $Config.appName, 'OK', 'Information') | Out-Null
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

# Panel 4 (Freeze, Audio & Gaming Fixes) Actions
$Window.FindName('BtnFreezeFull').Add_Click({
    $ans = [System.Windows.MessageBox]::Show("ระบบจะสร้างจุดสำรอง (Restore Point) แก้ตั้งค่าพลังงาน/MPO และซ่อมไฟล์ Windows (ใช้เวลา 5-15 นาที)`n`nต้องการดำเนินการต่อหรือไม่?", $Config.appName, 'YesNo', 'Question')
    if ($ans -ne 'Yes') { return }
    Invoke-SafeRestorePoint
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
    Invoke-SafeRestorePoint
    Apply-FreezeAndPowerTweaks -FullCleanUi $false
    Write-AppLog "รีสตาร์ทบริการเสียง Windows..."
    Stop-Service Audiosrv -Force -ErrorAction SilentlyContinue
    Stop-Service AudioEndpointBuilder -Force -ErrorAction SilentlyContinue
    Start-Service AudioEndpointBuilder -ErrorAction SilentlyContinue
    Start-Service Audiosrv -ErrorAction SilentlyContinue
    Write-AppLog "แก้ค้าง + รีสตาร์ทระบบเสียงเรียบร้อย (แนะนำรีสตาร์ทเครื่อง 1 ครั้ง)"
})

$Window.FindName('BtnAudioReset').Add_Click({
    Write-AppLog "กำลังรีเซ็ตระบบเสียงและไมโครโฟน..."
    Stop-Service Audiosrv -Force -ErrorAction SilentlyContinue
    Stop-Service AudioEndpointBuilder -Force -ErrorAction SilentlyContinue
    Start-Service AudioEndpointBuilder -ErrorAction SilentlyContinue
    Start-Service Audiosrv -ErrorAction SilentlyContinue
    Start-Process control.exe -ArgumentList 'mmsys.cpl'
    Write-AppLog "รีเซ็ตระบบเสียงและเปิดหน้าตั้งค่าเสียงเรียบร้อย"
})

$Window.FindName('BtnFixStore').Add_Click({
    Write-AppLog "กำลังล้างแคช Microsoft Store และซ่อมแอป..."
    Start-Process 'wsreset.exe'
    $storePkg = Get-AppxPackage -AllUsers -Name 'Microsoft.WindowsStore' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($storePkg) {
        try {
            Add-AppxPackage -DisableDevelopmentMode -Register (Join-Path $storePkg.InstallLocation 'AppXManifest.xml') -ErrorAction SilentlyContinue
        } catch {
            # Ignore if store is already active
        }
    }
    Write-AppLog "สั่งล้างแคชและซ่อม Microsoft Store เรียบร้อย"
})

$Window.FindName('BtnSyncTime').Add_Click({
    Invoke-SyncBangkokTime
    [System.Windows.MessageBox]::Show("ปรับเวลาเครื่องให้ตรงเวลาไทยแล้ว: $((Get-Date).ToString('dd/MM/yyyy HH:mm:ss'))", $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.FindName('BtnFreezeDiag').Add_Click({
    $diag = Export-FreezeDiagLog
    Start-Process notepad.exe $diag
})

$Window.FindName('BtnGameRuntimes').Add_Click({
    Install-WingetPackageBatch -Title 'Install Game Runtimes (DirectX + VC++ + .NET 8)' -Packages @($Config.gameRuntimes)
})

$Window.FindName('BtnGameGpuReset').Add_Click({ Invoke-GpuQuickReset })

$Window.FindName('BtnDisableGameDvr').Add_Click({
    Invoke-SafeRestorePoint
    $gameCfg = 'HKCU:\System\GameConfigStore'
    if (-not (Test-Path $gameCfg)) { New-Item -Path $gameCfg -Force | Out-Null }
    Set-ItemProperty -Path $gameCfg -Name 'GameDVR_Enabled' -Value 0 -Type DWord
    $dvrKey = 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\GameDVR'
    if (-not (Test-Path $dvrKey)) { New-Item -Path $dvrKey -Force | Out-Null }
    Set-ItemProperty -Path $dvrKey -Name 'AppCaptureEnabled' -Value 0 -Type DWord
    $polDvr = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR'
    if (-not (Test-Path $polDvr)) { New-Item -Path $polDvr -Force | Out-Null }
    Set-ItemProperty -Path $polDvr -Name 'AllowGameDVR' -Value 0 -Type DWord
    Write-AppLog "ปิดตัวอัดหน้าจอเกมเบื้องหลัง (Game DVR) เรียบร้อย"
    [System.Windows.MessageBox]::Show("ปิดระบบอัดหน้าจอเกมเบื้องหลัง (Game DVR) เรียบร้อยครับ", $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.FindName('BtnToggleHags').Add_Click({
    Invoke-SafeRestorePoint
    $gfxKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers'
    if (-not (Test-Path $gfxKey)) { New-Item -Path $gfxKey -Force | Out-Null }
    $cur = Get-ItemProperty -Path $gfxKey -Name 'HwSchMode' -ErrorAction SilentlyContinue
    if ($cur -and $cur.HwSchMode -eq 2) {
        Set-ItemProperty -Path $gfxKey -Name 'HwSchMode' -Value 1 -Type DWord
        $msg = "เปลี่ยนโหมดเร่งการ์ดจอ (HAGS) เป็น 'ปิด' แล้ว (แก้เกมเก่า/OBS กระตุก) — กรุณารีสตาร์ทเครื่อง"
    } else {
        Set-ItemProperty -Path $gfxKey -Name 'HwSchMode' -Value 2 -Type DWord
        $msg = "เปลี่ยนโหมดเร่งการ์ดจอ (HAGS) เป็น 'เปิด' แล้ว (สำหรับ DLSS Frame Gen) — กรุณารีสตาร์ทเครื่อง"
    }
    Write-AppLog $msg
    [System.Windows.MessageBox]::Show($msg, $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.FindName('BtnOpenGraphics').Add_Click({
    Write-AppLog "เปิดหน้าตั้งค่าเลือกการ์ดจอแยกสำหรับเกม..."
    Start-Process 'ms-settings:display-advancedgraphics'
})

$Window.FindName('BtnGameCheckVal').Add_Click({ Invoke-CheckValorantReady })

# Panel 5 (Health & Stress Test) Actions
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
    Write-AppLog "เปิดหน้าต่างเทสต์ความเร็ว CPU / RAM / SSD..."
    Start-ConsoleTask -Title 'Quick Auto-Test (CPU / RAM / Disk)' -ScriptBody $script
})

$Window.FindName('BtnChkdsk').Add_Click({
    Write-AppLog "เปิดหน้าต่างสแกนไดรฟ์ C: ออนไลน์..."
    Start-ConsoleTask -Title 'Online Disk Scan (chkdsk C: /scan)' -ScriptBody "chkdsk C: /scan"
})

$Window.FindName('BtnMdsched').Add_Click({
    Write-AppLog "เปิดเปิดตัวเช็ก RAM ของ Windows (mdsched.exe)..."
    Start-Process mdsched.exe
})

# Sidebar Revert All (PIN-Protected)
$Window.FindName('BtnRevertAll').Add_Click({
    if (-not (Show-AdminPinDialog -ActionTitle 'ยกเลิกการตั้งค่าที่ปรับไป (ไม่ลบไฟล์หรือโปรแกรม)')) { return }

    Write-AppLog "กำลังยกเลิกการตั้งค่าที่ปรับไปกลับเป็นค่าเดิมของ Windows..."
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
    Remove-ItemProperty -Path 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR' -Name 'AllowGameDVR' -ErrorAction SilentlyContinue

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

    $revertedArrow = $false
    if (Test-ShortcutArrowRemoved) {
        Set-ShortcutArrowHidden -Hide $false
        $revertedArrow = $true
    }

    if ($revertedArrow) { Invoke-RefreshIconCache } else { Invoke-RefreshExplorer }
    Update-ShortcutArrowButton
    Update-StartupSummary
    Write-AppLog "ยกเลิกการตั้งค่ากลับเป็นค่าเดิมเรียบร้อย (ไม่ลบไฟล์หรือโปรแกรมใดๆ)"
    [System.Windows.MessageBox]::Show("ยกเลิกการตั้งค่าที่ปรับไปเรียบร้อยแล้ว (ไม่ได้ลบไฟล์หรือโปรแกรมใดๆ) กรุณารีสตาร์ทเครื่อง 1 ครั้ง", $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.Add_ContentRendered({
    Update-ShortcutArrowButton
    Update-StartupSummary
})
Write-AppLog "พร้อมใช้งาน ($Mode Mode) - $($Config.credit)"
$null = $Window.ShowDialog()
