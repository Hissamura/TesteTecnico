object fMenu: TfMenu
  Left = 0
  Top = 0
  Caption = 'Menu'
  ClientHeight = 571
  ClientWidth = 867
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsMDIForm
  Menu = MainMenu1
  WindowState = wsMaximized
  TextHeight = 15
  object MainMenu1: TMainMenu
    Left = 304
    Top = 224
    object nmCadastros: TMenuItem
      Caption = 'Cadastros'
      object nmCadPessoas: TMenuItem
        Caption = 'Pessoas'
        OnClick = nmCadPessoasClick
      end
    end
  end
end
