unit Main.Form;

interface

uses Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Horse, Vcl.StdCtrls, Vcl.Samples.Spin, Vcl.Mask, Vcl.ExtCtrls, Vcl.ComCtrls;

type
  TfrmMain = class(TForm)
    edtPort: TSpinEdit;
    Button1: TButton;
    leKey: TLabeledEdit;
    leCrt: TLabeledEdit;
    Button2: TButton;
    Button3: TButton;
    OpenDialog1: TOpenDialog;
    lePassword: TLabeledEdit;
    StatusBar1: TStatusBar;
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    function GetFile(const description, extension: string): string;
    procedure Start;
    procedure OnGetPassword(var Password: string);
  end;

var
  frmMain: TfrmMain;

implementation

uses IdSSLOpenSSL;

{$R *.dfm}

procedure TfrmMain.Button1Click(Sender: TObject);
begin
  Start;
end;

procedure TfrmMain.Button2Click(Sender: TObject);
begin
  leKey.Text := GetFile('Private Key', '*key');
end;

procedure TfrmMain.Button3Click(Sender: TObject);
begin
  leCrt.Text := GetFile('Public Key', '*crt');
end;

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  THorse.Get('/ping',
    procedure(Req: THorseRequest; Res: THorseResponse)
    begin
      Res.Send('securite pong');
    end);
end;

function TfrmMain.GetFile(const description, extension: string): string;
begin
  Result := EmptyStr;
  OpenDialog1.Filter := description + '|' + extension;
  if OpenDialog1.Execute() then
  begin
    if OpenDialog1.FileName <> EmptyStr then
      Result := OpenDialog1.FileName;
  end;
end;

procedure TfrmMain.OnGetPassword(var Password: string);
begin
  Password := lePassword.Text;
end;

procedure TfrmMain.Start;
begin
  THorse.IOHandleSSL
    .KeyFile(leKey.Text)
    .CertFile(leCrt.Text)
    .OnGetPassword(Self.OnGetPassword)
    .SSLVersions([sslvTLSv1_2])
    .Active(True);

  THorse.Listen(edtPort.Value,
    procedure
    begin
      StatusBar1.Panels.Items[0].Text := Format('Securite Server is running on https://%s:%d', [THorse.Host, THorse.Port]);
    end);
end;

end.
