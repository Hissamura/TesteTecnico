unit EnderecoRepositoryFD;

interface

uses
  System.SysUtils,
  Data.DB,
  FireDAC.Comp.Client,
  Endereco,
  EnderecoRepositoryIntf;

type
  TEnderecoRepositoryFD = class(TInterfacedObject, IEnderecoRepository)
  private
    FConnection: TFDConnection;
  public
    constructor Create(AConnection: TFDConnection);
    destructor Destroy; override;

    procedure Inserir(AIdPessoa: Int64; const ACep: string);
    procedure Atualizar(AIdPessoa: Int64; const ACep: string);
    procedure Excluir(AIdPessoa: Int64);
  end;

implementation

{ TEnderecoRepositoryFD }

constructor TEnderecoRepositoryFD.Create(AConnection: TFDConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

destructor TEnderecoRepositoryFD.Destroy;
begin
  FConnection.Free;
  inherited;
end;

procedure TEnderecoRepositoryFD.Inserir(AIdPessoa: Int64;
  const ACep: string);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConnection;
    Q.SQL.Text :=
      'insert into endereco (idpessoa, dscep) ' +
      'values (:idpessoa, :cep)';

    Q.ParamByName('idpessoa').AsLargeInt := AIdPessoa;
    Q.ParamByName('cep').AsString := ACep;

    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure TEnderecoRepositoryFD.Atualizar(AIdPessoa: Int64;
  const ACep: string);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConnection;
    Q.SQL.Text :=
      'update endereco ' +
      'set dscep = :cep ' +
      'where idpessoa = :idpessoa';

    Q.ParamByName('idpessoa').AsLargeInt := AIdPessoa;
    Q.ParamByName('cep').AsString := ACep;

    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure TEnderecoRepositoryFD.Excluir(AIdPessoa: Int64);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConnection;
    Q.SQL.Text :=
      'delete from endereco where idpessoa = :idpessoa';

    Q.ParamByName('idpessoa').AsLargeInt := AIdPessoa;

    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

end.

