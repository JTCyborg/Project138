object Form1: TForm1
  Left = 306
  Top = 127
  BorderStyle = bsDialog
  Caption = 'MuLtiColoR 2BitPlaNe ConveRter'
  ClientHeight = 629
  ClientWidth = 790
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  OldCreateOrder = False
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 13
  object imFrom: TImage
    Left = 8
    Top = 24
    Width = 256
    Height = 192
  end
  object imTo: TImage
    Left = 272
    Top = 24
    Width = 256
    Height = 192
    OnMouseDown = imToMouseDown
    OnMouseMove = imToMouseMove
  end
  object Label1: TLabel
    Left = 0
    Top = 321
    Width = 52
    Height = 13
    Caption = 'Brightness:'
  end
  object Label2: TLabel
    Left = 0
    Top = 358
    Width = 42
    Height = 13
    Caption = 'Contrast:'
  end
  object Label3: TLabel
    Left = 0
    Top = 339
    Width = 51
    Height = 13
    Caption = 'Saturation:'
  end
  object Label4: TLabel
    Left = 118
    Top = 356
    Width = 70
    Height = 13
    Caption = 'Multicolor level'
  end
  object Label5: TLabel
    Left = 88
    Top = 0
    Width = 87
    Height = 13
    Caption = 'Normalized picture'
  end
  object Label6: TLabel
    Left = 352
    Top = 0
    Width = 97
    Height = 13
    Caption = 'ZX Spectrum screen'
  end
  object Label8: TLabel
    Left = 118
    Top = 323
    Width = 67
    Height = 13
    Caption = 'Dithering level'
  end
  object lbIP2: TLabel
    Left = 192
    Top = 0
    Width = 73
    Height = 13
    AutoSize = False
  end
  object lbIP1: TLabel
    Left = 8
    Top = 0
    Width = 73
    Height = 13
    AutoSize = False
  end
  object Label7: TLabel
    Left = 306
    Top = 422
    Width = 39
    Height = 13
    Caption = 'x width='
  end
  object Label9: TLabel
    Left = 457
    Top = 422
    Width = 43
    Height = 13
    Caption = 'y height='
  end
  object Label10: TLabel
    Left = 6
    Top = 444
    Width = 35
    Height = 13
    Caption = 'kcolerr:'
  end
  object imToTmp: TImage
    Left = 536
    Top = 24
    Width = 256
    Height = 192
    OnMouseDown = imToMouseDown
    OnMouseMove = imToMouseMove
  end
  object Label11: TLabel
    Left = 272
    Top = 0
    Width = 26
    Height = 13
    Caption = 'brush'
  end
  object Label12: TLabel
    Left = 648
    Top = 0
    Width = 29
    Height = 13
    Caption = 'Model'
  end
  object ImToTmpGrey: TImage
    Left = 534
    Top = 224
    Width = 256
    Height = 192
    OnMouseDown = imToMouseDown
    OnMouseMove = imToMouseMove
  end
  object ImToTmpGrey2: TImage
    Left = 534
    Top = 416
    Width = 256
    Height = 192
    OnMouseDown = imToMouseDown
    OnMouseMove = imToMouseMove
  end
  object Memo1: TMemo
    Left = 8
    Top = 232
    Width = 257
    Height = 89
    Lines.Strings = (
      'Alone Coder 2007'
      'in bottomright image: LMB=set topleft corner, '
      'RMB=set bottomright corner'
      'in topright image: LMB=re-texturize with chunks, '
      'RMB=re-texturize with Floyd'
      '8=brush size. Click "save" after re-texturizing')
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 0
  end
  object ScrollBox1: TScrollBox
    Left = 272
    Top = 216
    Width = 256
    Height = 201
    HorzScrollBar.Tracking = True
    VertScrollBar.Tracking = True
    TabOrder = 1
    object Image1: TImage
      Left = 0
      Top = 0
      Width = 105
      Height = 105
      OnMouseDown = Image1MouseDown
      OnMouseMove = Image1MouseMove
    end
  end
  object edBrightness: TEdit
    Left = 56
    Top = 320
    Width = 57
    Height = 21
    TabOrder = 2
    Text = '0'
    OnChange = edBrightnessChange
  end
  object edContrast: TEdit
    Left = 56
    Top = 357
    Width = 57
    Height = 21
    TabOrder = 3
    Text = '1.25'
    OnChange = edBrightnessChange
  end
  object btConvMCX: TButton
    Left = 192
    Top = 424
    Width = 73
    Height = 17
    Caption = 'to MCX!!!'
    TabOrder = 4
    OnClick = btConvMCXClick
  end
  object btOpen: TButton
    Left = 8
    Top = 216
    Width = 193
    Height = 17
    Caption = 'Select File'
    TabOrder = 5
    OnClick = btOpenClick
  end
  object btConvGiga: TButton
    Left = 192
    Top = 440
    Width = 73
    Height = 17
    Caption = 'to Gigascreen'
    TabOrder = 6
    OnClick = btConvGigaClick
  end
  object btConv6912: TButton
    Left = 120
    Top = 440
    Width = 73
    Height = 17
    Caption = 'to 6912'
    TabOrder = 7
    OnClick = btConv6912Click
  end
  object edColor: TEdit
    Left = 56
    Top = 338
    Width = 57
    Height = 21
    TabOrder = 8
    Text = '1'
    OnChange = edBrightnessChange
  end
  object btConvMC: TButton
    Left = 120
    Top = 424
    Width = 73
    Height = 17
    Caption = 'to MultiColor'
    TabOrder = 9
    OnClick = btConvMCClick
  end
  object edPrior: TEdit
    Left = 136
    Top = 367
    Width = 33
    Height = 21
    TabOrder = 10
    Text = '1.0'
  end
  object Button1: TButton
    Left = 0
    Top = 216
    Width = 9
    Height = 105
    TabOrder = 11
    OnClick = Button1Click
  end
  object cbDith: TCheckBox
    Left = 200
    Top = 336
    Width = 65
    Height = 17
    Caption = 'Floyd'
    Checked = True
    State = cbChecked
    TabOrder = 12
  end
  object edDithLevel: TEdit
    Left = 136
    Top = 336
    Width = 33
    Height = 21
    TabOrder = 13
    Text = '1.0'
    OnChange = edDithLevelChange
  end
  object btSaveDraw: TButton
    Left = 496
    Top = 0
    Width = 33
    Height = 17
    Caption = 'save'
    Enabled = False
    TabOrder = 14
    OnClick = btSaveDrawClick
  end
  object edRadius: TEdit
    Left = 304
    Top = -2
    Width = 26
    Height = 21
    TabOrder = 15
    Text = '8'
  end
  object udRadius: TUpDown
    Left = 330
    Top = -2
    Width = 16
    Height = 21
    Associate = edRadius
    Min = 1
    Max = 20
    Position = 8
    TabOrder = 16
    Wrap = False
  end
  object btLoadZX: TButton
    Left = 456
    Top = 0
    Width = 33
    Height = 17
    Caption = 'load'
    TabOrder = 17
    OnClick = ImLoadClick
  end
  object cbChunk5: TCheckBox
    Left = 200
    Top = 351
    Width = 65
    Height = 17
    Caption = '5 chunks'
    TabOrder = 18
    OnClick = edBrightnessChange
  end
  object cbEcoImg: TCheckBox
    Left = 0
    Top = 410
    Width = 89
    Height = 17
    Caption = 'Giga as *.emg'
    TabOrder = 19
  end
  object cbBrightOnly: TCheckBox
    Left = 200
    Top = 320
    Width = 73
    Height = 17
    Caption = 'Bright Only'
    TabOrder = 20
    OnClick = edBrightnessChange
  end
  object edXmin: TEdit
    Left = 272
    Top = 416
    Width = 33
    Height = 21
    TabOrder = 21
    Text = '0'
    OnChange = edXminChange
  end
  object edWidth: TEdit
    Left = 344
    Top = 416
    Width = 33
    Height = 21
    TabOrder = 22
    Text = '0'
    OnChange = edWidthChange
  end
  object edYmin: TEdit
    Left = 424
    Top = 416
    Width = 33
    Height = 21
    TabOrder = 23
    Text = '0'
    OnChange = edXminChange
  end
  object edHeight: TEdit
    Left = 496
    Top = 416
    Width = 33
    Height = 21
    TabOrder = 24
    Text = '0'
    OnChange = edHeightChange
  end
  object cbFix: TCheckBox
    Left = 384
    Top = 421
    Width = 41
    Height = 17
    Caption = '3:4'
    Checked = True
    State = cbChecked
    TabOrder = 25
  end
  object btConv8col: TButton
    Left = 272
    Top = 440
    Width = 73
    Height = 17
    Caption = 'to 8col'
    TabOrder = 26
    OnClick = btConv8colClick
  end
  object cbCHRS: TCheckBox
    Left = 0
    Top = 426
    Width = 113
    Height = 17
    Caption = '6912/Giga as *.ch$'
    TabOrder = 27
  end
  object cbMCFilter: TCheckBox
    Left = 0
    Top = 378
    Width = 113
    Height = 17
    Caption = 'Palette centering'
    TabOrder = 28
  end
  object cbProjecting: TCheckBox
    Left = 0
    Top = 394
    Width = 113
    Height = 17
    Caption = 'Color projecting'
    TabOrder = 29
  end
  object cbLimitMC: TCheckBox
    Left = 200
    Top = 367
    Width = 65
    Height = 17
    Caption = 'Limit MC'
    TabOrder = 30
    OnClick = edBrightnessChange
  end
  object Button2: TButton
    Left = 208
    Top = 216
    Width = 57
    Height = 17
    Caption = 'Pal'
    TabOrder = 31
    OnClick = Button2Click
  end
  object cbEvenMC: TCheckBox
    Left = 200
    Top = 383
    Width = 65
    Height = 17
    Caption = 'Even MC'
    Checked = True
    State = cbChecked
    TabOrder = 32
    OnClick = edBrightnessChange
  end
  object cbBrightGrey: TCheckBox
    Left = 200
    Top = 399
    Width = 73
    Height = 17
    Caption = 'Bright grey'
    Checked = True
    State = cbChecked
    TabOrder = 33
    OnClick = edBrightnessChange
  end
  object btConvRMode: TButton
    Left = 120
    Top = 392
    Width = 73
    Height = 17
    Caption = 'to R-Mode'
    TabOrder = 34
    OnClick = btConvRModeClick
  end
  object edkcolerr: TEdit
    Left = 48
    Top = 442
    Width = 33
    Height = 21
    TabOrder = 35
    Text = '0.0'
    OnChange = edBrightnessChange
  end
  object btConvR48Mode: TButton
    Left = 120
    Top = 408
    Width = 73
    Height = 17
    Caption = 'to R48-Mode'
    TabOrder = 36
    OnClick = btConvR48ModeClick
  end
  object cbRModeNoise: TCheckBox
    Left = 192
    Top = 463
    Width = 89
    Height = 17
    Caption = 'R-Mode noise'
    Checked = True
    State = cbChecked
    TabOrder = 37
    OnClick = edBrightnessChange
  end
  object OpenDialog1: TOpenPictureDialog
    Filter = 
      'Pictures (*.bmp, *.png, *.tga, *.jpg, *.gif)|*.bmp;*.png;*.tga;*' +
      '.jpg;*.gif|all|*.*'
    Options = [ofHideReadOnly, ofEnableSizing, ofForceShowHidden]
    Left = 88
    Top = 136
  end
  object zxOpenDialog: TOpenDialog
    Filter = 'all zx|*.mcx;*.scr;*.mc;*.img;*.emg|all|*.*'
    Left = 344
    Top = 136
  end
  object OpenDialog2: TOpenDialog
    Filter = 'palette (*.act)|*.act|all|*.*'
    Left = 168
    Top = 144
  end
end
