program ServidorRest;

{$APPTYPE CONSOLE}

{$R *.res}

uses
  System.SysUtils,
  Endereco in 'Domain\Endereco.pas',
  Pessoa in 'Domain\Pessoa.pas',
  FDConnectionFactory in 'Infra\FDConnectionFactory.pas',
  PessoaRepositoryIntf in 'Repository\Interfaces\PessoaRepositoryIntf.pas',
  PessoaRepositoryFD in 'Repository\Implementations\PessoaRepositoryFD.pas',
  PessoaService in 'Service\PessoaService.pas',
  Horse,
  Horse.Jhonson,
  PessoaController in 'Controller\PessoaController.pas',
  ViaCepService in 'Service\ViaCepService.pas',
  EnderecoIntegracaoThread in 'Threads\EnderecoIntegracaoThread.pas',
  FireDAC.Stan.Def,
  FireDAC.Stan.Async,
  FireDAC.Stan.Pool,
  FireDAC.Phys,
  FireDAC.Phys.PG,
  FireDAC.Phys.PGDef,
  FireDAC.UI.Intf,
  FireDAC.VCLUI.Wait,
  FireDAC.DApt,
  FireDAC.Comp.DataSet,
  FireDAC.Comp.Client,
  EnderecoRepositoryFD in 'Repository\Implementations\EnderecoRepositoryFD.pas',
  EnderecoRepositoryIntf in 'Repository\Interfaces\EnderecoRepositoryIntf.pas';

begin
  try
    Writeln('Iniciando Servidor REST...');
    THorse.Use(Jhonson);
    TPessoaController.RegistrarRotas;

    THorse.Listen(9000,
      procedure
      begin
        Writeln('Servidor escutando na porta 9000');
      end
    );

  except
    on E: Exception do
      Writeln(E.ClassName, ': ', E.Message);
  end;
end.
