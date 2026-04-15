unit uMenu;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.Menus, uPessoa;

type
  TfMenu = class(TForm)
    MainMenu1: TMainMenu;
    nmCadastros: TMenuItem;
    nmCadPessoas: TMenuItem;
    procedure nmCadPessoasClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  fMenu: TfMenu;

implementation

{$R *.dfm}

procedure TfMenu.nmCadPessoasClick(Sender: TObject);
var
  Frm: TFrmPessoa;
begin
  // evita abrir mais de uma vez
  Frm := TFrmPessoa(Application.FindComponent('FrmPessoa'));

  if not Assigned(Frm) then
  begin
    Frm := TFrmPessoa.Create(Application);
    Frm.Name := 'FrmPessoa'; // importante para o FindComponent
    Frm.Show;
  end
  else
    Frm.BringToFront;
end;

end.
