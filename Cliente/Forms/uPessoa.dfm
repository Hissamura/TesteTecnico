object frmPessoa: TfrmPessoa
  Left = 0
  Top = 0
  Caption = 'Cadastro de Pessoa'
  ClientHeight = 567
  ClientWidth = 988
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsMDIChild
  Visible = True
  WindowState = wsMaximized
  OnClose = FormClose
  OnCreate = FormCreate
  TextHeight = 15
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 988
    Height = 567
    ActivePage = tabPesquisa
    Align = alClient
    Style = tsFlatButtons
    TabOrder = 0
    OnChange = PageControl1Change
    object tabPesquisa: TTabSheet
      Caption = 'Pesquisa'
      object lblDocumentoPesq: TLabel
        Left = 20
        Top = 20
        Width = 63
        Height = 15
        Caption = 'Documento'
      end
      object lblNomePesq: TLabel
        Left = 163
        Top = 20
        Width = 33
        Height = 15
        Caption = 'Nome'
      end
      object lblRegistros: TLabel
        Left = 0
        Top = 489
        Width = 980
        Height = 15
        Align = alBottom
        ExplicitWidth = 3
      end
      object btnAtualizarCEP: TButton
        Left = 447
        Top = 383
        Width = 170
        Height = 25
        Caption = 'Atualizar Endere'#231'os (ViaCEP)'
        TabOrder = 7
        OnClick = btnAtualizarCEPClick
      end
      object btnPesquisar: TBitBtn
        Left = 325
        Top = 40
        Width = 75
        Height = 25
        Caption = 'Pesquisar'
        TabOrder = 2
        OnClick = btnPesquisarClick
      end
      object edtDocumentoPesq: TEdit
        Left = 19
        Top = 41
        Width = 121
        Height = 23
        TabOrder = 0
        TextHint = 'Documento'
      end
      object grPessoas: TDBGrid
        Left = 20
        Top = 83
        Width = 941
        Height = 129
        DataSource = dsPessoa
        TabOrder = 8
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        OnDblClick = grPessoasDblClick
      end
      object grEnderecos: TDBGrid
        Left = 20
        Top = 218
        Width = 941
        Height = 153
        DataSource = dsEndereco
        TabOrder = 9
        TitleFont.Charset = DEFAULT_CHARSET
        TitleFont.Color = clWindowText
        TitleFont.Height = -12
        TitleFont.Name = 'Segoe UI'
        TitleFont.Style = []
        OnDblClick = grEnderecosDblClick
      end
      object edtNomePesq: TEdit
        Left = 163
        Top = 41
        Width = 121
        Height = 23
        TabOrder = 1
        TextHint = 'Nome/Sobrenome'
      end
      object btnApagar: TBitBtn
        Left = 183
        Top = 383
        Width = 75
        Height = 25
        Caption = 'Apagar'
        TabOrder = 5
        OnClick = btnApagarClick
      end
      object btnNovo: TBitBtn
        Left = 20
        Top = 383
        Width = 75
        Height = 25
        Caption = 'Novo'
        TabOrder = 3
        OnClick = btnNovoClick
      end
      object btnEditar: TBitBtn
        Left = 102
        Top = 383
        Width = 75
        Height = 25
        Caption = 'Editar'
        TabOrder = 4
        OnClick = btnEditarClick
      end
      object btnImportarLote: TButton
        Left = 349
        Top = 383
        Width = 92
        Height = 25
        Caption = 'Importar Lote'
        TabOrder = 6
        OnClick = btnImportarLoteClick
      end
      object ProgressBar1: TProgressBar
        Left = 0
        Top = 504
        Width = 980
        Height = 30
        Align = alBottom
        Smooth = True
        TabOrder = 10
      end
    end
    object tabManutencao: TTabSheet
      Caption = 'Manuten'#231#227'o'
      ImageIndex = 1
      object lblDocumento: TLabel
        Left = 252
        Top = 19
        Width = 63
        Height = 15
        Caption = 'Documento'
      end
      object lblNatureza: TLabel
        Left = 20
        Top = 20
        Width = 47
        Height = 15
        Caption = 'Natureza'
      end
      object lblNome: TLabel
        Left = 20
        Top = 69
        Width = 33
        Height = 15
        Caption = 'Nome'
      end
      object lblSobrenome: TLabel
        Left = 252
        Top = 69
        Width = 61
        Height = 15
        Caption = 'Sobrenome'
      end
      object lblCEP: TLabel
        Left = 20
        Top = 127
        Width = 21
        Height = 15
        Caption = 'CEP'
      end
      object edtDocumento: TEdit
        Left = 252
        Top = 36
        Width = 200
        Height = 23
        TabOrder = 1
        TextHint = 'Documento'
      end
      object edtNome: TEdit
        Left = 20
        Top = 90
        Width = 200
        Height = 23
        TabOrder = 2
        TextHint = 'Nome'
      end
      object edtSobrenome: TEdit
        Left = 252
        Top = 90
        Width = 200
        Height = 23
        TabOrder = 3
        TextHint = 'Sobrenome'
      end
      object btnSalvar: TButton
        Left = 252
        Top = 147
        Width = 200
        Height = 25
        Caption = 'Salvar'
        TabOrder = 5
        OnClick = btnSalvarClick
      end
      object edtNatureza: TEdit
        Left = 20
        Top = 37
        Width = 200
        Height = 23
        TabOrder = 0
        TextHint = 'Natureza'
      end
      object edtCEP: TMaskEdit
        Left = 20
        Top = 148
        Width = 199
        Height = 23
        EditMask = '00000\-000;1;_'
        MaxLength = 9
        TabOrder = 4
        Text = '     -   '
      end
    end
  end
  object mtPessoa: TFDMemTable
    AfterScroll = mtPessoaAfterScroll
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 400
    Top = 232
  end
  object dsPessoa: TDataSource
    DataSet = mtPessoa
    Left = 400
    Top = 264
  end
  object mtEndereco: TFDMemTable
    FetchOptions.AssignedValues = [evMode]
    FetchOptions.Mode = fmAll
    ResourceOptions.AssignedValues = [rvSilentMode]
    ResourceOptions.SilentMode = True
    UpdateOptions.AssignedValues = [uvCheckRequired, uvAutoCommitUpdates]
    UpdateOptions.CheckRequired = False
    UpdateOptions.AutoCommitUpdates = True
    Left = 440
    Top = 232
  end
  object dsEndereco: TDataSource
    DataSet = mtEndereco
    Left = 440
    Top = 264
  end
  object OpenDialog1: TOpenDialog
    Left = 304
    Top = 224
  end
end
