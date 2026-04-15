program ClienteVCL;

uses
  Vcl.Forms,
  uMenu in 'Forms\uMenu.pas' {fMenu},
  PessoaApiService in 'Service\PessoaApiService.pas',
  uPessoa in 'Forms\uPessoa.pas' {frmPessoa};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfMenu, fMenu);
  Application.Run;
end.
