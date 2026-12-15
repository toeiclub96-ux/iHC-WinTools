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
    [System.Windows.MessageBox]::Show("ไม่พบไฟล์ config.json ที่ $ConfigPath", "iHC WinTools", 'OK', 'Error') | Out-Null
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
        Title="iHC WinTools"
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
                        <TextBlock x:Name="TxtAppTitle" Text="iHC WinTools" FontSize="17" FontWeight="Bold" Foreground="{StaticResource TextPrimaryBrush}"/>
                        <TextBlock Text="ชุดเครื่องมือช่วยเหลือ ตรวจเช็ก และดูแล Windows 10 / 11 (ชี้เมาส์ค้างที่ปุ่มเพื่อดูทริกการใช้งาน)" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}"/>
                    </StackPanel>
                </StackPanel>
                <StackPanel DockPanel.Dock="Right" Orientation="Horizontal" VerticalAlignment="Center">
                    <Border Background="{StaticResource BgActiveNavBrush}" BorderBrush="#BFDBFE" BorderThickness="1" CornerRadius="5" Padding="9,4" Margin="0,0,8,0">
                        <TextBlock x:Name="TxtVersionBadge" Text="v1.5.0" FontSize="11.5" FontWeight="SemiBold" Foreground="{StaticResource AccentBrush}"/>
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
                                ToolTip="ยกเลิกการตั้งค่าทั้งหมดในหมวดตั้งค่าและแก้ค้างกลับเป็นค่าเริ่มต้นของ Windows (ต้องกรอก PIN ยืนยันก่อนทำ)">
                            <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                <Path Width="13" Height="13" Stretch="Uniform" Margin="0,0,7,0" VerticalAlignment="Center"
                                      Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.8"
                                      StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                      Data="M 5,11 H 19 V 20 H 5 Z M 8,11 V 7 A 4,4 0 0 1 16,7 V 11"/>
                                <TextBlock Text="คืนค่าเริ่มต้น Windows" VerticalAlignment="Center"/>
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
                                <TextBlock Text="รายการตั้งค่าระบบพื้นฐาน (สร้างจุดคืนค่าระบบให้อัตโนมัติก่อนแก้ไข)" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="ตั้งค่ามาตรฐานคนไทยครบในคลิกเดียว ลดอาการปุ่มเปลี่ยนภาษาไม่ติดและปิดสิ่งกวนใจ" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,8"/>
                                <CheckBox x:Name="ChkLang" IsChecked="True" Content="ภาษาไทย/EN + ปุ่มตัวหนอน (~) + เวลาไทย UTC+7 + Region ไทย (พ.ศ.) + Non-Unicode ไทย"
                                          ToolTip="เพิ่มแป้นพิมพ์ไทย-อังกฤษ ตั้งปุ่ม ~ สลับภาษา ตั้งเวลาไทยและภาษาไทยสำหรับโปรแกรมเก่า (แก้ปัญหาภาษาต่างดาว)"/>
                                <CheckBox x:Name="ChkDesktop" IsChecked="True" Content="โชว์ไอคอน 4 ตัว (This PC, ถังขยะ, Control Panel, User's Files) + นามสกุลไฟล์ + เปิด This PC"
                                          ToolTip="นำไอคอนสำคัญกลับมาวางหน้าจอ เปิดดูนามสกุลไฟล์ (.exe/.jpg) ป้องกันกดไฟล์หลอก และคงหน้าตา Windows 11 เดิมไว้"/>
                                <CheckBox x:Name="ChkPerf" IsChecked="True" Content="High Performance + ปิดพักไฟ USB/PCIe + ปิด Fast Startup/MPO + ปิด Mouse Accel + ปิดโฆษณา/Widget/Startup OneDrive"
                                          ToolTip="ลดอาการกระตุกเสียงช็อตจากโหมดประหยัดไฟ เมาส์นิ่งตรงมือ ปิดโฆษณา Start/Bing และปิดการเปิด OneDrive อัตโนมัติ"/>
                                <CheckBox x:Name="ChkUAC" IsChecked="True" Content="ปิดหน้าต่างถาม UAC เป็น Never notify (คง EnableLUA=1 ให้แอป Store ใช้งานได้)"
                                          ToolTip="ไม่ให้หน้าต่างถามยืนยัน Yes/No เด้งกวนใจเวลาเปิดโปรแกรมหรือแก้ตั้งค่า เหมาะกับเครื่องที่เจ้าของดูแลเอง"/>
                                <TextBlock Text="หมายเหตุ: การปิด UAC เหมาะกับเครื่องที่ดูแลเอง และควรรีสตาร์ทเครื่อง 1 ครั้งหลังตั้งค่าเสร็จ" FontSize="11.5" Foreground="{StaticResource TextMutedBrush}" Margin="22,2,0,12"/>
                                <StackPanel Orientation="Horizontal">
                                    <Button x:Name="BtnApplySetup" Content="เริ่มตั้งค่าตามที่เลือก" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,0"
                                            ToolTip="สร้าง Restore Point แล้วตั้งค่าเฉพาะหัวข้อที่ติ๊กถูกไว้ด้านบนทั้งหมดในรอบเดียว"/>
                                    <Button x:Name="BtnRestartExplorer" Content="รีสตาร์ท Explorer" Style="{StaticResource SecondaryBtn}"
                                            ToolTip="ใช้รีเฟรชหน้าจอ Desktop และ Taskbar ทันทีเมื่อไอคอนหรือหน้าต่าง Explorer ค้าง"/>
                                </StackPanel>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,2">
                                    <TextBlock Text="ติดตั้งโปรแกรมพื้นฐานผ่าน Winget / ตัวติดตั้งแท้ (ต้องต่อเน็ต)" FontWeight="SemiBold" VerticalAlignment="Center"/>
                                    <StackPanel Orientation="Horizontal" DockPanel.Dock="Right" HorizontalAlignment="Right">
                                        <Button x:Name="BtnAppsAll" Content="เลือกทั้งหมด" Style="{StaticResource CompactSecondaryBtn}" Margin="0,0,6,0"
                                                ToolTip="ติ๊กเลือกโปรแกรมทุกตัวในรายการนี้"/>
                                        <Button x:Name="BtnAppsNone" Content="ไม่เลือก" Style="{StaticResource CompactSecondaryBtn}"
                                                ToolTip="ล้างการติ๊กเลือกทั้งหมด เพื่อเลือกเฉพาะตัวที่ต้องการ"/>
                                    </StackPanel>
                                </DockPanel>
                                <TextBlock Text="ติดตั้งอัตโนมัติไร้ของแถม (มีทั้ง UltraViewer, RustDesk และ Malwarebytes ให้ติ๊กเลือกในช่องเดียวกัน)" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,8"/>
                                <UniformGrid x:Name="PanelBasicApps" Columns="2" Margin="0,0,0,12"/>
                                <Button x:Name="BtnInstallApps" Content="ติดตั้งโปรแกรมที่เลือก" Style="{StaticResource PrimaryBtn}" HorizontalAlignment="Left"
                                        ToolTip="เปิดหน้าต่างติดตั้งโปรแกรมที่ติ๊กไว้ทีละตัวแบบเงียบอัตโนมัติ (ต้องต่ออินเทอร์เน็ต)"/>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 2: Admin Support & Quick Case Tools -->
                <ScrollViewer x:Name="PanelAdmin" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="เครื่องมือแอดมินออนไลน์ &amp; แก้เคสด่วน" FontSize="17" FontWeight="SemiBold" Foreground="{StaticResource TextPrimaryBrush}" Margin="0,0,0,12"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="เช็กเคสลูกค้า &amp; สำรองระบบ (1 คลิก)" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="ดึงข้อมูลสเปก เช็กสิทธิ์เกม Valorant และสร้างจุดคืนค่า Windows ก่อนปรับแต่งเครื่อง" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="3">
                                    <Button x:Name="BtnCopySpec" Content="Copy สรุปสเปก 1 คลิก" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ดึงสเปกสำคัญ (OS, เมนบอร์ด/BIOS, CPU, RAM+บัส, GPU+Driver, SSD, สถานะ Windows) ก๊อปปี้ลง Clipboard พร้อมแปะส่งแชททันที"/>
                                    <Button x:Name="BtnCheckValorant" Content="เช็ก Valorant / TPM" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ตรวจใน 3 วิว่า UEFI, Secure Boot, TPM 2.0, Core Isolation และ Windows License พร้อมเล่นเกมที่มีระบบกันโกง Vanguard หรือไม่"/>
                                    <Button x:Name="BtnCreateRestore" Content="สร้าง Restore Point" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="สร้างจุดคืนค่าระบบ (System Restore Point) ไว้ย้อนกลับหากแก้ไขหรือลงไดรเวอร์แล้วเกิดปัญหา"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="แก้เน็ตและ Proxy ด่วน ล้างไฟล์ขยะ &amp; รีโมทช่วยเหลือ" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="แก้ปัญหาเข้าเว็บไม่ได้ ติด Proxy ค้าง ปิงแกว่ง ไดรฟ์ C: เต็ม หรือเกมกระตุกจาก Cache โดยไม่แตะไฟล์งานส่วนตัว" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnNetReset" Content="รีเซ็ตเน็ต &amp; Proxy ด่วน (DNS/Winsock/IP)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ล้าง DNS Cache, รีเซ็ต Winsock/TCP-IP และล้างค่า Proxy (WinINET + WinHTTP) ที่ค้างจากการต่อ VPN หรือไวรัส แก้ปัญหาต่อเน็ตได้แต่เข้าเว็บไม่ได้"/>
                                    <Button x:Name="BtnPingTest" Content="เช็ก Ping &amp; IP ออกเน็ต" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="โชว์ IP/DNS ปัจจุบันและยิง Ping ทดสอบออกเน็ตไป 8.8.8.8 และ 1.1.1.1 เพื่อดูว่าเน็ตหลุดหรือปิงกระโดด"/>
                                    <Button x:Name="BtnCleanTemp" Content="ล้างขยะปลอดภัย (Temp + Shader Cache)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ลบเฉพาะไฟล์ขยะชั่วคราว (%TEMP%, Windows\Temp) และ GPU Shader Cache ช่วยคืนพื้นที่ไดรฟ์ C: และลดกระตุกหลังอัปไดรเวอร์ (ไม่แตะ Desktop/Documents)"/>
                                    <Button x:Name="BtnInstUltraViewer" Content="ติดตั้ง UltraViewer (รีโมท)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ติดตั้งโปรแกรม UltraViewer ผ่าน Winget เพื่อใช้รีโมทช่วยเหลือลูกค้า"/>
                                    <Button x:Name="BtnOpenRustDesk" Content="ติดตั้ง RustDesk อัตโนมัติ (ล่าสุด)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ดึง RustDesk เวอร์ชันล่าสุดจาก GitHub ของผู้พัฒนาแล้วติดตั้งให้อัตโนมัติทันที"/>
                                    <Button x:Name="BtnOpenWinUpdate" Content="เปิดหน้า Windows Update" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="เปิดหน้าตั้งค่า Windows Update เพื่อกดเช็กแพตช์หรือดูประวัติการอัปเดตล่าสุด"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ปุ่มลัดเปิดหน้าต่างช่างด่วน" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="เปิดหน้าต่างระบบสำคัญของ Windows ที่แอดมินใช้บ่อยโดยไม่ต้องพิมพ์คำสั่งเอง" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="3">
                                    <Button x:Name="BtnOpenRel" Content="Reliability Monitor" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="เปิดกราฟประวัติวันและเวลาที่โปรแกรมแฮงก์หรือจอฟ้า อ่านง่ายกว่า Event Viewer เยอะ เหมาะเช็กย้อนหลังเวลาลูกค้าบอกว่าเพิ่งดับไป"/>
                                    <Button x:Name="BtnOpenSound" Content="Sound Classic" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="เปิดหน้าตั้งค่าลำโพง/ไมโครโฟนแบบดั้งเดิม (mmsys.cpl) ใช้สลับอุปกรณ์หลักหรือปิดเสียงรบกวนได้ไว"/>
                                    <Button x:Name="BtnOpenDevMgmt" Content="Device Manager" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="เปิดดูรายการฮาร์ดแวร์และเช็กเครื่องหมายตกใจสีเหลืองเมื่อไดรเวอร์ไม่ครบ"/>
                                    <Button x:Name="BtnOpenDiskMgmt" Content="Disk Management" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="เปิดจัดการพาร์ติชัน Format หรือกำหนดตัวอักษรไดรฟ์ SSD/HDD ลูกใหม่ที่เพิ่งเสียบ"/>
                                    <Button x:Name="BtnOpenNcpa" Content="Network Adapters" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="เปิดหน้าจัดการการ์ด LAN/Wi-Fi เพื่อตั้งค่า DNS หรือปิด-เปิดการ์ดเน็ต"/>
                                    <Button x:Name="BtnOpenTaskMgr" Content="Task Manager" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="เปิดดูโปรแกรมที่กิน CPU/RAM/Disk สูงผิดปกติ และปิดโปรแกรมที่ค้าง"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <!-- Reset Windows Prep Card -->
                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="เตรียมรีเซ็ต Windows ระยะไกล (ล้างเครื่อง + ข้ามหน้าตั้งค่า OOBE)" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <Border Background="#FEF2F2" BorderBrush="#FCA5A5" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                                    <TextBlock Text="คำเตือนสำคัญ: ใช้สำหรับล้างเครื่องระยะไกล (ข้ามหน้าเลือกประเทศและข้ามใส่เมล สร้าง Local Admin ชื่อ User ไม่มีรหัสผ่าน และวาง iHC_WinTools.cmd รอหน้า Desktop ใหม่) — ข้อมูลทั้งหมดในเครื่องจะถูกลบถาวร!" FontSize="12" Foreground="#991B1B" TextWrapping="Wrap"/>
                                </Border>
                                <CheckBox x:Name="ChkResetAutoSetup" IsChecked="True" Content="ตั้งค่าหลังลง Windows อัตโนมัติหลังเข้า Desktop (ภาษาไทย/EN, ปุ่ม ~, เวลา, ไอคอน 4 ตัว, High Perf, UAC)"
                                          ToolTip="สั่งรันชุดตั้งค่าหลังลง Windows ให้เองอัตโนมัติเมื่อเข้าหน้า Desktop ใหม่ครั้งแรก"/>
                                <CheckBox x:Name="ChkResetUltraViewer" IsChecked="False" Content="ติดตั้ง UltraViewer อัตโนมัติหลังเข้า Desktop (ต้องต่อสาย LAN ไว้)"
                                          ToolTip="สั่งโหลดและติดตั้ง UltraViewer อัตโนมัติหลังรีเซ็ตเสร็จ (ทำงานเมื่อมีเน็ต/ต่อสาย LAN)"/>
                                <CheckBox x:Name="ChkResetRustDesk" IsChecked="False" Content="ติดตั้ง RustDesk อัตโนมัติหลังเข้า Desktop (ต้องต่อสาย LAN ไว้)"
                                          ToolTip="สั่งโหลดและติดตั้ง RustDesk เวอร์ชันล่าสุดอัตโนมัติหลังรีเซ็ตเสร็จ (ทำงานเมื่อมีเน็ต/ต่อสาย LAN)"/>
                                <UniformGrid Columns="2" Margin="0,8,0,0">
                                    <Button x:Name="BtnPrepReset" Style="{StaticResource DangerBtn}" Margin="0,0,8,0"
                                            ToolTip="ตรวจ WinRE และ BitLocker -> วางไฟล์ข้าม OOBE ใน C:\Recovery\AutoApply -> เปิดหน้า Reset ให้ลูกค้ากดยืนยัน (ต้องกรอก PIN)">
                                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                            <Path Width="13" Height="13" Stretch="Uniform" Margin="0,0,7,0" VerticalAlignment="Center"
                                                  Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.8"
                                                  StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                                  Data="M 5,11 H 19 V 20 H 5 Z M 8,11 V 7 A 4,4 0 0 1 16,7 V 11"/>
                                            <TextBlock Text="เตรียมรีเซ็ต Windows (ข้าม OOBE + เปิดหน้า Reset)" VerticalAlignment="Center"/>
                                        </StackPanel>
                                    </Button>
                                    <Button x:Name="BtnClearResetPrep" Content="ล้างไฟล์เตรียม Reset (AutoApply)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="ใช้ลบไฟล์ข้าม OOBE ที่ฝากไว้ใน C:\Recovery\AutoApply ออกให้สะอาด กรณีกดเตรียมไว้แล้วเปลี่ยนใจไม่รีเซ็ต"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 3: Drivers & RGB -->
                <ScrollViewer x:Name="PanelDriver" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="จัดการไดรเวอร์ &amp; ซอฟต์แวร์ปรับไฟ RGB" FontSize="17" FontWeight="SemiBold" Foreground="{StaticResource TextPrimaryBrush}" Margin="0,0,0,12"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="จัดการไดรเวอร์ &amp; ล้างไดรเวอร์การ์ดจอ (ไม่ชน Windows Update)" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="เลือกใช้งานตามอาการได้ทันที (สำหรับเครื่องลงใหม่แนะนำดึงจาก Windows Update -&gt; ค่ายแท้ -&gt; ล็อกกัน WU ทับ)" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnScanHW" Content="เช็กฮาร์ดแวร์ &amp; ไดรเวอร์ที่ขาด" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="สแกนรุ่นเมนบอร์ด/CPU/การ์ดจอ และตรวจว่ามีอุปกรณ์ไหนขาดไดรเวอร์ (เครื่องหมายตกใจ) พร้อมเช็กสถานะล็อก WU"/>
                                    <Button x:Name="BtnWuDrivers" Content="ดึงไดรเวอร์ผ่าน Windows Update" Style="{StaticResource PrimaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ให้ Windows Update ดึงไดรเวอร์พื้นฐานที่ผ่านรับรอง (LAN/Wi-Fi/Audio/Bluetooth) มาติดตั้งอัตโนมัติ ปลอดภัยไม่ชนกัน"/>
                                    <Button x:Name="BtnAutoVendor" Content="เปิด/ลงตัวอัปเดตค่ายแท้ (NV/AMD/Intel)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ตรวจค่ายการ์ดจอ/CPU แล้วเปิดหน้าโหลด NVIDIA App / AMD Auto-Detect หรือลง Intel Driver Assistant จากผู้ผลิตโดยตรง"/>
                                    <Button x:Name="BtnBackupDrv" Content="แบ็กอัปไดรเวอร์ลง Desktop" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ดึงไดรเวอร์ทั้งหมดในเครื่องไปเก็บที่ Desktop\Driver_Backup ช่วยชีวิตเวลาล้างเครื่องลง Windows ใหม่แล้วการ์ด Wi-Fi/LAN หาย สามารถชี้กลับมาลงได้ทันที"/>
                                    <Button x:Name="BtnLockWu" Content="ล็อกกัน WU ทับไดรเวอร์" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ป้องกัน Windows Update แอบถอยเวอร์ชันไดรเวอร์การ์ดจอทีหลัง (ยังรับแพตช์ความปลอดภัย Windows ตามปกติ)"/>
                                    <Button x:Name="BtnUnlockWu" Content="ปลดล็อก WU (คืนค่าเดิม)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="เปิดให้ Windows Update กลับมาค้นหาและอัปเดตไดรเวอร์ได้ตามเดิมเมื่อต้องการ"/>
                                    <Button x:Name="BtnInstSdio" Content="ลง SDIO (Snappy Driver Origin)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ติดตั้ง Snappy Driver Installer Origin ฟรี ไม่มีโฆษณา ใช้สแกนหาไดรเวอร์ลึกตาม Hardware ID สำหรับเครื่องหาไดรเวอร์ยากหรือทำชุดออฟไลน์"/>
                                    <Button x:Name="BtnGpuQuickReset" Content="รีเซ็ตการ์ดจอ &amp; ล้าง Shader (ไว ไม่ต้องรีบูต)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="รีสตาร์ทไดรเวอร์การ์ดจอผ่านระบบ Windows และล้าง GPU Shader Cache แก้อาการภาพค้าง/จอดำชั่วคราว/เกมกระตุกหลังอัปไดรเวอร์"/>
                                    <Button x:Name="BtnGpuDeepClean" Style="{StaticResource DangerBtn}" Margin="0,0,8,0"
                                            ToolTip="ลง/เปิด Display Driver Uninstaller (DDU) และเลือกให้รีสตาร์ทเข้า Safe Mode เพื่อล้างไดรเวอร์การ์ดจอเก่าทิ้งให้เกลี้ยง (ต้องใส่ PIN ยืนยัน)">
                                        <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                                            <Path Width="13" Height="13" Stretch="Uniform" Margin="0,0,7,0" VerticalAlignment="Center"
                                                  Stroke="{Binding Foreground, RelativeSource={RelativeSource AncestorType=Button}}" StrokeThickness="1.8"
                                                  StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round" Fill="Transparent"
                                                  Data="M 5,11 H 19 V 20 H 5 Z M 8,11 V 7 A 4,4 0 0 1 16,7 V 11"/>
                                            <TextBlock Text="ล้างไดรเวอร์การ์ดจอแบบ DDU (Safe Mode)" VerticalAlignment="Center"/>
                                        </StackPanel>
                                    </Button>
                                    <Button x:Name="BtnExitSafeMode" Content="ออกจาก Safe Mode กลับ Windows ปกติ" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="ลบคำสั่งบูต Safe Mode ออก (bcdedit /deletevalue safeboot) ใช้กดหลังจากล้าง DDU ใน Safe Mode เสร็จแล้วต้องการบูตกลับโหมดปกติ"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ปรับไฟ RGB &amp; ซอฟต์แวร์เมนบอร์ด / การ์ดจอสะอาด" FontWeight="SemiBold" Margin="0,0,0,6"/>
                                <Border Background="#FFFBEB" BorderBrush="#FDE68A" BorderThickness="1" CornerRadius="6" Padding="10,8" Margin="0,0,0,10">
                                    <TextBlock Text="คำแนะนำ: ควรเลือกใช้โปรแกรมปรับไฟ RGB เพียงตัวเดียว ห้ามลงหลายค่ายซ้อนกันเพราะอาจแย่งคุม RAM จนเครื่องค้างหรือเสียงช็อต" FontSize="12" Foreground="#92400E" TextWrapping="Wrap"/>
                                </Border>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnOpenRgb" Content="ติดตั้ง OpenRGB (แนะนำ - เบา)" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"
                                            ToolTip="โปรแกรมคุมไฟ RGB ตัวเดียวจบ กินสเปกน้อย ไม่มีโฆษณา และไม่แย่งทรัพยากรเครื่องจนเสียงช็อต"/>
                                    <Button x:Name="BtnSignalRgb" Content="ติดตั้ง SignalRGB (เอฟเฟกต์ครบ)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="โปรแกรมซิงก์ไฟ RGB ข้ามค่าย (เช่น คีย์บอร์ด+RAM+การ์ดจอ) เหมาะสำหรับสายแต่งเอฟเฟกต์ไฟวิ่งต่อเนื่อง"/>
                                    <Button x:Name="BtnNvClean" Content="ติดตั้ง NVCleanstall (ไดรเวอร์ NV สะอาด)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="เครื่องมือเลือกติดตั้งไดรเวอร์ NVIDIA เฉพาะส่วนที่จำเป็น ตัดส่วนเกินและ Telemetry ออก ช่วยให้เครื่องเบาและเสถียรขึ้น"/>
                                    <Button x:Name="BtnMbSoftware" Content="ตรวจเมนบอร์ด &amp; เปิดเว็บค่ายแท้" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="อ่านยี่ห้อเมนบอร์ดในเครื่องแล้วเปิดหน้าโหลดซอฟต์แวร์แท้ (ASUS Armoury Crate / MSI Center / GIGABYTE Control Center / ASRock)"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 4: Freeze, Audio & Gaming Fixes -->
                <ScrollViewer x:Name="PanelFreeze" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="แก้ปัญหาคอมค้าง เสียงช็อต ระบบ Windows &amp; ปัญหาเกม" FontSize="17" FontWeight="SemiBold" Foreground="{StaticResource TextPrimaryBrush}" Margin="0,0,0,12"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="แก้คอมค้าง กระตุก เสียงช็อต และซ่อมระบบ Windows" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="ช่วยตัดปัญหา DPC Latency พุ่ง, เสียงหาย/ไมค์ช็อต, Store พัง, เวลาเพี้ยน และไฟล์ระบบเสียหาย" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnFreezeFull" Content="แก้ค้าง + เสียงช็อต + ซ่อม Windows (DISM/SFC)" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"
                                            ToolTip="สร้าง Restore Point แล้วปิด USB/PCIe Sleep, Fast Startup, MPO + รีสตาร์ทเสียง + ซ่อมไฟล์ Windows (5-15 นาที) + สร้าง Log"/>
                                    <Button x:Name="BtnFreezeQuick" Content="แก้ค้าง + เสียงช็อต (ชุดไว 5 วิ)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="สร้าง Restore Point แล้วแก้ค่าพลังงาน, MPO, Fast Startup และรีสตาร์ทเสียงแบบเร่งด่วนโดยไม่รอ DISM/SFC"/>
                                    <Button x:Name="BtnAudioReset" Content="รีเซ็ตระบบเสียง &amp; ไมค์ (Audio Reset)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="รีสตาร์ทบริการเสียง Windows (Audiosrv / AudioEndpointBuilder) แล้วเปิดหน้าตั้งค่าเสียง Classic เพื่อเช็กไมค์/หูฟัง"/>
                                    <Button x:Name="BtnFixStore" Content="ซ่อม Microsoft Store &amp; แอปติดเครื่อง" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ล้าง Cache Microsoft Store (wsreset) และลงทะเบียนแอป Store ใหม่ แก้อาการโหลดเกม Xbox/Store ค้างหรือเปิดแอปไม่ออก"/>
                                    <Button x:Name="BtnSyncTime" Content="ซิงก์เวลาเครื่องใหม่ (แก้ SSL / Anti-Cheat)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ตั้งโซนเวลาไทย (UTC+7) และบังคับซิงก์เวลาจากเซิร์ฟเวอร์ แก้ปัญหาเข้าเว็บขึ้นเวลาผิด, Steam/Discord ไม่เชื่อมต่อ หรือเกมกันโกงเด้ง"/>
                                    <Button x:Name="BtnFreezeDiag" Content="เก็บ Log วินิจฉัยค้าง/เสียงช็อต (Desktop)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="ดึงข้อมูลสเปกและ Event Error ค้าง/การ์ดจอ/SSD ไว้ใน Desktop\PC_Freeze_Diag.txt โดยไม่แก้ไขค่าใดๆ"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="แก้ปัญหาเกมโดยเฉพาะ (FPS ตก / จอฟ้า / เปิดเกมไม่ขึ้น / Anti-Cheat)" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="แก้ครบเคสเปิดเกมขึ้นขาดไฟล์ dll, FPS ดรอปจากโปรแกรมอัดจอ, HAGS ชนเกม, หรือสลับไปใช้การ์ดจอออนบอร์ด" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnGameRuntimes" Content="ลงชุด Runtime เกมครบ (DirectX + VC++ + .NET 8)" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ติดตั้ง DirectX, Visual C++ (x64/x86) และ .NET Desktop Runtime 8 ครบชุด แก้อาการเปิดเกมไม่ได้หรือขึ้นขาดไฟล์ .dll"/>
                                    <Button x:Name="BtnGameGpuReset" Content="รีเซ็ตการ์ดจอ &amp; ล้าง Shader Cache" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ล้าง DirectX / NVIDIA / AMD Shader Cache และรีสตาร์ทไดรเวอร์การ์ดจอ แก้อาการเกมกระตุกช่วงเข้าแมตช์หรือภาพเพี้ยน"/>
                                    <Button x:Name="BtnDisableGameDvr" Content="ปิด Xbox Game Bar / อัดจอเบื้องหลัง" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,8"
                                            ToolTip="ปิดระบบอัดวิดีโอเกมเบื้องหลัง (Game DVR) ของ Windows ช่วยลดอาการ FPS ตก เฟรมไทม์แกว่ง และ Input Lag ในเกม"/>
                                    <Button x:Name="BtnToggleHags" Content="สลับ HAGS (ปิด/เปิด GPU Scheduling)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="สลับ Hardware-Accelerated GPU Scheduling (HwSchMode): ปิดเพื่อแก้เกมเก่า/OBS กระตุก หรือเปิดเพื่อใช้ DLSS Frame Gen (มีผลหลังรีสตาร์ท)"/>
                                    <Button x:Name="BtnOpenGraphics" Content="เปิดตั้งค่าเลือกการ์ดจอแยกสำหรับเกม" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="เปิดหน้า Windows Graphics Settings เพื่อบังคับให้เกมใช้การ์ดจอแยก High Performance แทนการ์ดจอออนบอร์ด"/>
                                    <Button x:Name="BtnGameCheckVal" Content="เช็กพร้อมเล่น Valorant / Secure Boot / TPM" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="ตรวจความพร้อม UEFI, Secure Boot, TPM 2.0 และ HVCI สำหรับเกมที่ใช้ระบบกันโกง Vanguard"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>
                    </StackPanel>
                </ScrollViewer>

                <!-- Panel 5: Health & Stress Test -->
                <ScrollViewer x:Name="PanelHealth" VerticalScrollBarVisibility="Auto" Visibility="Collapsed">
                    <StackPanel>
                        <TextBlock Text="เช็กสเปกเครื่อง สุขภาพอุปกรณ์ &amp; เทสต์ความเสถียร" FontSize="17" FontWeight="SemiBold" Foreground="{StaticResource TextPrimaryBrush}" Margin="0,0,0,12"/>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <TextBlock Text="ตรวจเช็กสเปกและทดสอบอัตโนมัติ" FontWeight="SemiBold" Margin="0,0,0,2"/>
                                <TextBlock Text="ช่วยตรวจสอบสุขภาพ SSD, ประวัติจอฟ้า/Error และวัดความเร็วพื้นฐานของเครื่องก่อนส่งเทสต์หนัก" FontSize="12" Foreground="{StaticResource TextSecondaryBrush}" Margin="0,0,0,10"/>
                                <UniformGrid Columns="2">
                                    <Button x:Name="BtnHealthReport" Content="สร้างรายงานสเปก + สุขภาพ SSD + Error" Style="{StaticResource PrimaryBtn}" Margin="0,0,8,8"
                                            ToolTip="สร้างไฟล์ PC_Health_Report.txt รวมสเปก RAM แยกแถว/บัส, สุขภาพและอุณหภูมิ SSD, แบตเตอรี่ และ Error จอฟ้า/ค้างใน 10 วินาที"/>
                                    <Button x:Name="BtnQuickBench" Content="Quick Auto-Test (CPU / RAM / Disk 1-2 นาที)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,8"
                                            ToolTip="ใช้ตัวทดสอบมาตรฐานของ Windows (winsat) ทดสอบความเร็ว CPU, RAM และ Disk C: แล้วสรุปผลลงไฟล์อัตโนมัติ"/>
                                    <Button x:Name="BtnChkdsk" Content="สแกนดิสก์ C: ออนไลน์ (chkdsk /scan)" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0"
                                            ToolTip="ตรวจความสมบูรณ์ของระบบไฟล์ไดรฟ์ C: แบบปลอดภัย ไม่ต้องรีสตาร์ทเครื่อง"/>
                                    <Button x:Name="BtnMdsched" Content="เปิดตัวเช็ก RAM ของ Windows (mdsched)" Style="{StaticResource SecondaryBtn}" Margin="0,0,0,0"
                                            ToolTip="เปิดตัวทดสอบ RAM ในตัว Windows (สามารถเลือก Restart เพื่อสแกน RAM อย่างละเอียดก่อนเข้า Windows ได้)"/>
                                </UniformGrid>
                            </StackPanel>
                        </Border>

                        <Border Style="{StaticResource CardStyle}">
                            <StackPanel>
                                <DockPanel Margin="0,0,0,2">
                                    <TextBlock Text="ติดตั้งโปรแกรม Stress Test ระดับช่าง (Winget)" FontWeight="SemiBold" VerticalAlignment="Center"/>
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
        $licText = if ($lic -and $lic.LicenseStatus -eq 1) { 'Activated' } else { 'Not Activated' }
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
    Write-AppLog "กำลังสร้างจุดคืนค่าระบบ (System Restore Point)..."
    try {
        Enable-ComputerRestore -Drive "$($env:SystemDrive)\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description 'iHC WinTools Auto-Backup' -RestorePointType 'MODIFY_SETTINGS' -ErrorAction Stop
        $script:RestorePointCreated = $true
        Write-AppLog "สร้างจุดคืนค่าระบบสำเร็จ (iHC WinTools Auto-Backup)"
    } catch {
        $script:RestorePointCreated = $true
        Write-AppLog "ข้ามการสร้างจุดคืนค่าระบบ (อาจเพิ่งสร้างไปภายใน 24 ชม. หรือ System Restore ถูกปิดไว้: $($_.Exception.Message))"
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
    Install-WingetPackageBatch -Title 'iHC WinTools - Install Apps' -Packages $selected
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
    Install-WingetPackageBatch -Title 'iHC WinTools - Install Stress Test Tools' -Packages @($Config.stressTools)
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
          <Description>iHC WinTools Post-Reset Setup</Description>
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

Log '=== iHC WinTools Post-Reset Auto Setup ==='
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
        $licStatus = if ($lic -and $lic.LicenseStatus -eq 1) { 'Activated' } else { 'Not Activated / Check' }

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
    [System.Windows.MessageBox]::Show("ล้าง Shader Cache ($mb MB) และรีสตาร์ทไดรเวอร์การ์ดจอเรียบร้อยครับ", $Config.appName, 'OK', 'Information') | Out-Null
}

function Invoke-RefreshExplorer {
    Write-AppLog "กำลังรีสตาร์ท Explorer..."
    Get-Process explorer -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Process explorer.exe
}

function Invoke-SyncBangkokTime {
    Write-AppLog "กำลังตั้งโซนเวลาไทย (UTC+7) และซิงก์เวลาจากเซิร์ฟเวอร์..."
    & tzutil /s "SE Asia Standard Time" | Out-Null
    & net start w32time 2>$null | Out-Null
    & w32tm /resync /force 2>&1 | Out-Null
    Write-AppLog "ซิงก์เวลาปัจจุบันเรียบร้อย: $((Get-Date).ToString('dd/MM/yyyy HH:mm:ss'))"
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

    Invoke-SyncBangkokTime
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

# Panel 1 (Post-Install Setup) Actions
$Window.FindName('BtnApplySetup').Add_Click({
    $ans = [System.Windows.MessageBox]::Show("ระบบจะสร้างจุดคืนค่าระบบ (Restore Point) อัตโนมัติก่อน แล้วเริ่มตั้งค่าหัวข้อที่เลือก`n`nต้องการดำเนินการต่อหรือไม่?", $Config.appName, 'YesNo', 'Question')
    if ($ans -ne 'Yes') { return }

    try {
        Invoke-SafeRestorePoint
        $needExplorer = $false
        if ($Window.FindName('ChkLang').IsChecked) { Apply-LanguageAndRegion }
        if ($Window.FindName('ChkDesktop').IsChecked) { Apply-DesktopAndExplorer; $needExplorer = $true }
        if ($Window.FindName('ChkPerf').IsChecked) { Apply-FreezeAndPowerTweaks -FullCleanUi $true; $needExplorer = $true }
        if ($Window.FindName('ChkUAC').IsChecked) { Apply-UacNeverNotify }
        if ($needExplorer) { Invoke-RefreshExplorer }
        Update-StartupSummary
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

# Panel 2 (Admin Support) Actions
$Window.FindName('BtnCopySpec').Add_Click({ Invoke-CopySpecSummary })
$Window.FindName('BtnCheckValorant').Add_Click({ Invoke-CheckValorantReady })
$Window.FindName('BtnCreateRestore').Add_Click({
    Invoke-SafeRestorePoint -ForcePrompt
    [System.Windows.MessageBox]::Show("ดำเนินการสร้างจุดคืนค่าระบบเสร็จสิ้น (ตรวจสอบผลในช่อง Log ด้านล่าง)", $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.FindName('BtnNetReset').Add_Click({
    $ans = [System.Windows.MessageBox]::Show("ระบบจะล้าง DNS, รีเซ็ต Winsock/TCP-IP และล้างค่า Proxy ทั้งหมด (อาจทำให้รีโมทหลุดชั่วคราว และต้องรีสตาร์ทเครื่อง 1 ครั้ง)`n`nต้องการดำเนินการต่อหรือไม่?", $Config.appName, 'YesNo', 'Warning')
    if ($ans -ne 'Yes') { return }
    Invoke-SafeRestorePoint
    Write-AppLog "กำลังล้าง DNS, รีเซ็ต Winsock / TCP-IP และล้างค่า Proxy (WinINET + WinHTTP)..."
    & ipconfig /flushdns 2>&1 | Out-Null
    & netsh winsock reset 2>&1 | Out-Null
    & netsh int ip reset 2>&1 | Out-Null
    & netsh winhttp reset proxy 2>&1 | Out-Null
    $inet = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings'
    Set-ItemProperty -Path $inet -Name 'ProxyEnable' -Value 0 -Type DWord -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $inet -Name 'ProxyServer' -ErrorAction SilentlyContinue
    Remove-ItemProperty -Path $inet -Name 'AutoConfigURL' -ErrorAction SilentlyContinue
    Write-AppLog "รีเซ็ตเน็ตและ Proxy เรียบร้อย กรุณารีสตาร์ทเครื่อง 1 ครั้ง"
    [System.Windows.MessageBox]::Show("ล้าง DNS, รีเซ็ต Winsock/IP และล้างค่า Proxy เรียบร้อย! กรุณารีสตาร์ทเครื่อง 1 ครั้ง", $Config.appName, 'OK', 'Information') | Out-Null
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
    [System.Windows.MessageBox]::Show("ล้างไฟล์ขยะชั่วคราวและ Shader Cache เรียบร้อย (คืนพื้นที่ประมาณ $mb MB)", $Config.appName, 'OK', 'Information') | Out-Null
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
    if (-not (Show-AdminPinDialog -ActionTitle 'เตรียมรีเซ็ต Windows และล้างข้อมูลทั้งหมด')) { return }

    $warnAns = [System.Windows.MessageBox]::Show(
        "[คำเตือนสำคัญ] การรีเซ็ตแบบล้างเครื่อง (Remove everything) จะลบไฟล์ รูปภาพ และโปรแกรมทั้งหมดบนเครื่องนี้อย่างถาวร!`n`n" +
        "หลังรีเซ็ตจะข้ามหน้าตั้งค่าประเทศ/อีเมล และสร้างบัญชีชื่อ 'User' (ไม่มีรหัสผ่าน)`n`n" +
        "ยืนยันว่าลูกค้าสำรองข้อมูลสำคัญแล้ว และต้องการเตรียมไฟล์รีเซ็ตใช่หรือไม่?",
        $Config.appName, 'YesNo', 'Warning')
    if ($warnAns -ne 'Yes') { return }

    # Pre-check 1: WinRE Status
    $reInfo = (& reagentc /info 2>&1) | Out-String
    if ($reInfo -notmatch 'Enabled') {
        Write-AppLog "[STOP] เครื่องนี้ปิด WinRE หรือไม่มี Recovery Partition"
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
            "[แจ้งเตือน BitLocker] ไดรฟ์ C: เปิดเข้ารหัส BitLocker อยู่!`n`nหากไม่มีรหัส BitLocker Recovery Key 48 หลัก เครื่องอาจติดล็อกหลังรีเซ็ตได้`n`nคุณมี BitLocker Recovery Key แล้วและต้องการทำต่อหรือไม่?",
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
            "ตรวจพบไฟล์ AutoApply Unattend.xml เดิมของโรงงาน/OEM ในเครื่อง`n`nต้องการสำรองไฟล์เดิมเป็น .oem.bak แล้ววางไฟล์ของเราแทนหรือไม่?",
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

        # Copy launcher to new Public Desktop
        $localCmd = Join-Path (Split-Path $BaseDir -Parent) 'iHC_WinTools.cmd'
        $destCmd = Join-Path $pubDeskDir 'iHC_WinTools.cmd'
        if (Test-Path -LiteralPath $localCmd) {
            Copy-Item -LiteralPath $localCmd -Destination $destCmd -Force
        } else {
            $onlineCmd = @(
                '@echo off'
                'setlocal'
                'title iHC WinTools Launcher'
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
        Write-AppLog "เตรียมไฟล์ AutoApply สำหรับรีเซ็ตข้าม OOBE เรียบร้อย ($autoRoot)"

        [System.Windows.MessageBox]::Show(
            "เตรียมไฟล์รีเซ็ตเรียบร้อยแล้ว! กำลังเปิดหน้า Reset this PC`n`n" +
            "ให้ลูกค้ากดตาม 3 ขั้นตอนนี้:`n" +
            "1. เลือก Remove everything (ลบทั้งหมด)`n" +
            "2. เลือก Local reinstall (แนะนำ เร็วกว่า) หรือ Cloud download`n" +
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
        Write-AppLog "ไม่พบไฟล์เตรียม Reset ของ iHC WinTools ค้างอยู่ในระบบ"
        [System.Windows.MessageBox]::Show("ไม่พบไฟล์เตรียม Reset ของ iHC WinTools ค้างอยู่ในเครื่องครับ", $Config.appName, 'OK', 'Information') | Out-Null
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

    Write-AppLog "ล้างไฟล์เตรียม Reset (AutoApply) เรียบร้อยแล้ว"
    [System.Windows.MessageBox]::Show("ล้างไฟล์เตรียม Reset ออกจาก C:\Recovery\AutoApply เรียบร้อยแล้วครับ", $Config.appName, 'OK', 'Information') | Out-Null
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
    $ans = [System.Windows.MessageBox]::Show("เมื่อเปิดล็อกนี้ Windows Update จะหยุดอัปเดตไดรเวอร์อัตโนมัติ (ยังรับแพตช์ความปลอดภัยปกติ) จนกว่าจะกดปลดล็อก`n`nต้องการเปิดล็อกหรือไม่?", $Config.appName, 'YesNo', 'Question')
    if ($ans -ne 'Yes') { return }
    Invoke-SafeRestorePoint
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

$Window.FindName('BtnGpuQuickReset').Add_Click({ Invoke-GpuQuickReset })

$Window.FindName('BtnGpuDeepClean').Add_Click({
    if (-not (Show-AdminPinDialog -ActionTitle 'ล้างไดรเวอร์การ์ดจอแบบ DDU (Safe Mode)')) { return }

    $dduExe = Get-ChildItem -Path (Join-Path $env:LOCALAPPDATA 'Microsoft\WinGet\Packages'), $env:ProgramFiles, ${env:ProgramFiles(x86)} -Filter 'Display Driver Uninstaller.exe' -Recurse -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $dduExe) {
        $installAns = [System.Windows.MessageBox]::Show("ยังไม่พบโปรแกรม DDU ในเครื่อง ต้องการติดตั้ง Display Driver Uninstaller ผ่าน Winget ตอนนี้เลยไหม?", $Config.appName, 'YesNo', 'Question')
        if ($installAns -eq 'Yes') {
            Install-WingetPackageBatch -Title 'Install DDU' -Packages @([PSCustomObject]@{ id = $Config.driverTools.ddu; source = 'winget'; name = 'Display Driver Uninstaller (DDU)' })
        }
        return
    }

    $choice = [System.Windows.MessageBox]::Show("พบ DDU แล้ว!`n- กด [Yes] = ตั้งบูตเข้า Safe Mode แล้วรีสตาร์ทเครื่องทันที (แนะนำสุด ล้างเกลี้ยง)`n  * หลังล้างเสร็จหากบูตวนเข้า Safe Mode ให้กดปุ่ม 'ออกจาก Safe Mode กลับ Windows ปกติ'`n- กด [No] = เปิด DDU ทันทีโดยไม่รีบูต`n- กด [Cancel] = ยกเลิก", $Config.appName, 'YesNoCancel', 'Warning')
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
    [System.Windows.MessageBox]::Show("ยกเลิก Safe Mode เรียบร้อยแล้ว! รีสตาร์ทเครื่องเพื่อกลับสู่ Windows ปกติได้เลย", $Config.appName, 'OK', 'Information') | Out-Null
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
    $ans = [System.Windows.MessageBox]::Show("ระบบจะสร้างจุดคืนค่าระบบ (Restore Point) แก้ตั้งค่าพลังงาน/MPO และรัน DISM + SFC (ใช้เวลาประมาณ 5-15 นาที)`n`nต้องการดำเนินการต่อหรือไม่?", $Config.appName, 'YesNo', 'Question')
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
    Write-AppLog "แก้ไขตั้งค่า + รีสตาร์ทระบบเสียงเรียบร้อย (แนะนำรีสตาร์ทเครื่อง 1 ครั้ง)"
})

$Window.FindName('BtnAudioReset').Add_Click({
    Write-AppLog "กำลังรีเซ็ตบริการเสียง (Audiosrv / AudioEndpointBuilder)..."
    Stop-Service Audiosrv -Force -ErrorAction SilentlyContinue
    Stop-Service AudioEndpointBuilder -Force -ErrorAction SilentlyContinue
    Start-Service AudioEndpointBuilder -ErrorAction SilentlyContinue
    Start-Service Audiosrv -ErrorAction SilentlyContinue
    Start-Process control.exe -ArgumentList 'mmsys.cpl'
    Write-AppLog "รีเซ็ตระบบเสียงและเปิดหน้า Sound Classic เรียบร้อย"
})

$Window.FindName('BtnFixStore').Add_Click({
    Write-AppLog "กำลังล้าง Cache Microsoft Store (wsreset) และซ่อมการลงทะเบียน Store..."
    Start-Process 'wsreset.exe'
    $storePkg = Get-AppxPackage -AllUsers -Name 'Microsoft.WindowsStore' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($storePkg) {
        try {
            Add-AppxPackage -DisableDevelopmentMode -Register (Join-Path $storePkg.InstallLocation 'AppXManifest.xml') -ErrorAction SilentlyContinue
        } catch {
            # Ignore if store is already active
        }
    }
    Write-AppLog "สั่งล้าง Cache และซ่อม Microsoft Store เรียบร้อย"
})

$Window.FindName('BtnSyncTime').Add_Click({
    Invoke-SyncBangkokTime
    [System.Windows.MessageBox]::Show("ซิงก์เวลาไทย (UTC+7) เรียบร้อย: $((Get-Date).ToString('dd/MM/yyyy HH:mm:ss'))", $Config.appName, 'OK', 'Information') | Out-Null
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
    Write-AppLog "ปิด Xbox Game Bar / Game DVR อัดจอเบื้องหลังเรียบร้อย (ช่วยลด FPS ตก)"
    [System.Windows.MessageBox]::Show("ปิดระบบอัดจอเบื้องหลัง (Game DVR) เรียบร้อยครับ", $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.FindName('BtnToggleHags').Add_Click({
    Invoke-SafeRestorePoint
    $gfxKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\GraphicsDrivers'
    if (-not (Test-Path $gfxKey)) { New-Item -Path $gfxKey -Force | Out-Null }
    $cur = Get-ItemProperty -Path $gfxKey -Name 'HwSchMode' -ErrorAction SilentlyContinue
    if ($cur -and $cur.HwSchMode -eq 2) {
        Set-ItemProperty -Path $gfxKey -Name 'HwSchMode' -Value 1 -Type DWord
        $msg = "เปลี่ยน HAGS เป็น 'ปิด (Off)' แล้ว (ช่วยแก้เกมเก่ากระตุก/OBS หน่วง) — กรุณารีสตาร์ทเครื่อง"
    } else {
        Set-ItemProperty -Path $gfxKey -Name 'HwSchMode' -Value 2 -Type DWord
        $msg = "เปลี่ยน HAGS เป็น 'เปิด (On)' แล้ว (จำเป็นสำหรับ DLSS Frame Generation) — กรุณารีสตาร์ทเครื่อง"
    }
    Write-AppLog $msg
    [System.Windows.MessageBox]::Show($msg, $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.FindName('BtnOpenGraphics').Add_Click({
    Write-AppLog "เปิดหน้าตั้งค่า Graphics Settings (เลือกการ์ดจอแยกสำหรับเกม)..."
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

# Sidebar Revert All (PIN-Protected)
$Window.FindName('BtnRevertAll').Add_Click({
    if (-not (Show-AdminPinDialog -ActionTitle 'คืนค่าเริ่มต้น Windows ทั้งหมด')) { return }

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

    Invoke-RefreshExplorer
    Update-StartupSummary
    Write-AppLog "คืนค่าเริ่มต้นของ Windows เรียบร้อย กรุณารีสตาร์ทเครื่อง 1 ครั้ง"
    [System.Windows.MessageBox]::Show("คืนค่าเริ่มต้นเรียบร้อยแล้ว กรุณารีสตาร์ทเครื่อง 1 ครั้ง", $Config.appName, 'OK', 'Information') | Out-Null
})

$Window.Add_ContentRendered({ Update-StartupSummary })
Write-AppLog "พร้อมใช้งาน ($Mode Mode) - $($Config.credit)"
$null = $Window.ShowDialog()
