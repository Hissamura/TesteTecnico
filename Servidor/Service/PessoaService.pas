unit PessoaService;

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  Pessoa,
  PessoaRepositoryIntf,
  EnderecoRepositoryFD,
  FDConnectionFactory,
  FireDAC.Comp.Client;

type
  TPessoaService = class
  private
    FPessoaRepository: IPessoaRepository;
    FEnderecoRepository: TEnderecoRepositoryFD;

    procedure ValidarPessoa(APessoa: TPessoa);
  public
    constructor Create(APessoaRepository: IPessoaRepository);

    procedure Inserir(APessoa: TPessoa);
    procedure Atualizar(APessoa: TPessoa);
    procedure Excluir(AIdPessoa: Int64);

    procedure InserirEmLote(APessoas: TObjectList<TPessoa>);
  end;

implementation

{ TPessoaService }

constructor TPessoaService.Create(APessoaRepository: IPessoaRepository);
var Conn: TFDConnection;
begin
  inherited Create;
  Conn := TFDConnectionFactory.NewConnection;
  FPessoaRepository := APessoaRepository;
  FEnderecoRepository := TEnderecoRepositoryFD.Create(Conn);
end;

procedure TPessoaService.ValidarPessoa(APessoa: TPessoa);
begin
  if APessoa = nil then
    raise Exception.Create('Pessoa não informada');

  if Trim(APessoa.Documento) = '' then
    raise Exception.Create('Documento da pessoa é obrigatório');

  if Trim(APessoa.NomePrimeiro) = '' then
    raise Exception.Create('Nome da pessoa é obrigatório');

  if not Assigned(APessoa.Endereco) then
    raise Exception.Create('Pessoa deve possuir endereço');

  if Trim(APessoa.Endereco.Cep) = '' then
    raise Exception.Create('CEP do endereço é obrigatório');
end;

procedure TPessoaService.Inserir(APessoa: TPessoa);
begin
  ValidarPessoa(APessoa);

  FPessoaRepository.Insert(APessoa);
  FEnderecoRepository.Inserir(APessoa.Id, APessoa.Endereco.Cep);
end;

procedure TPessoaService.Atualizar(APessoa: TPessoa);
begin
  if APessoa.Id <= 0 then
    raise Exception.Create('Pessoa inválida para atualização');

  ValidarPessoa(APessoa);

  FPessoaRepository.Update(APessoa);
  FEnderecoRepository.Atualizar(APessoa.Id, APessoa.Endereco.Cep);
end;

procedure TPessoaService.Excluir(AIdPessoa: Int64);
begin
  if AIdPessoa <= 0 then
    raise Exception.Create('Pessoa inválida para exclusão');

  FPessoaRepository.Delete(AIdPessoa);
end;

procedure TPessoaService.InserirEmLote(APessoas: TObjectList<TPessoa>);
var
  Conn: TFDConnection;
begin
  if (APessoas = nil) or (APessoas.Count = 0) then
    Exit;

  Conn := TFDConnectionFactory.NewConnection;
  try
    Conn.StartTransaction;
    try
      FPessoaRepository.InsertBatch(APessoas, Conn);
      Conn.Commit;
    except
      Conn.Rollback;
      raise;
    end;
  finally
    Conn.Free;
  end;
end;

end.

