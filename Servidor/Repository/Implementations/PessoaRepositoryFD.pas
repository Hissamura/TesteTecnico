unit PessoaRepositoryFD;

interface

uses
  System.Generics.Collections,
  FireDAC.Comp.Client,
  PessoaRepositoryIntf,
  Pessoa,
  Data.DB;

type
  TPessoaRepositoryFD = class(TInterfacedObject, IPessoaRepository)
  private
    FConnection: TFDConnection;
  public
    constructor Create(AConnection: TFDConnection);
    destructor Destroy; override;

    procedure Insert(APessoa: TPessoa);
    procedure Update(APessoa: TPessoa);
    procedure Delete(AIdPessoa: Int64);
    procedure InsertBatch(APessoas: TObjectList<TPessoa>;
      AConn: TFDConnection);
    property Connection: TFDConnection read FConnection write FConnection;
  end;

implementation

uses
  FireDAC.Comp.DataSet,
  FireDAC.Stan.Param,
  System.SysUtils;

{ TPessoaRepositoryFD }

constructor TPessoaRepositoryFD.Create(AConnection: TFDConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

destructor TPessoaRepositoryFD.Destroy;
begin
  FConnection.Free;
  inherited;
end;

procedure TPessoaRepositoryFD.Insert(APessoa: TPessoa);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConnection;
    Q.SQL.Text :=
      'insert into pessoa ' +
      '(flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro) ' +
      'values (:natureza, :doc, :nome1, :nome2, current_date) ' +
      'returning idpessoa';

    Q.ParamByName('natureza').AsSmallInt := APessoa.Natureza;
    Q.ParamByName('doc').AsString        := APessoa.Documento;
    Q.ParamByName('nome1').AsString      := APessoa.NomePrimeiro;
    Q.ParamByName('nome2').AsString      := APessoa.NomeSegundo;

    Q.Open;
    APessoa.Id := Q.Fields[0].AsLargeInt;

  finally
    Q.Free;
  end;
end;

procedure TPessoaRepositoryFD.Update(APessoa: TPessoa);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConnection;
    Q.SQL.Text :=
      'update pessoa set ' +
      'flnatureza = :natureza, ' +
      'dsdocumento = :doc, ' +
      'nmprimeiro = :nome1, ' +
      'nmsegundo = :nome2 ' +
      'where idpessoa = :id';

    Q.ParamByName('natureza').AsSmallInt := APessoa.Natureza;
    Q.ParamByName('doc').AsString        := APessoa.Documento;
    Q.ParamByName('nome1').AsString      := APessoa.NomePrimeiro;
    Q.ParamByName('nome2').AsString      := APessoa.NomeSegundo;
    Q.ParamByName('id').AsLargeInt       := APessoa.Id;

    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure TPessoaRepositoryFD.Delete(AIdPessoa: Int64);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConnection;
    Q.SQL.Text := 'delete from pessoa where idpessoa = :id';
    Q.ParamByName('id').AsLargeInt := AIdPessoa;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure TPessoaRepositoryFD.InsertBatch(
  APessoas: TObjectList<TPessoa>;
  AConn: TFDConnection
);
var
  QPessoa, QEndereco: TFDQuery;
  I: Integer;
  IdPessoa: Int64;
begin
  QPessoa  := TFDQuery.Create(nil);
  QEndereco := TFDQuery.Create(nil);
  try
    QPessoa.Connection  := AConn;
    QEndereco.Connection := AConn;

    // =========================
    // INSERT PESSOA
    // =========================
    QPessoa.SQL.Text :=
      'insert into pessoa ' +
      '(flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro) ' +
      'values (:natureza, :documento, :nome1, :nome2, current_date) ' +
      'returning idpessoa';

    QPessoa.Params.ParamByName('natureza').DataType := ftInteger;
    QPessoa.Params.ParamByName('documento').DataType := ftString;
    QPessoa.Params.ParamByName('nome1').DataType := ftString;
    QPessoa.Params.ParamByName('nome2').DataType := ftString;

    QPessoa.Prepare;

    // =========================
    // INSERT ENDERECO
    // =========================
    QEndereco.SQL.Text :=
      'insert into endereco (idpessoa, dscep) ' +
      'values (:idpessoa, :cep)';

    QEndereco.Params.ParamByName('idpessoa').DataType := ftLargeint;
    QEndereco.Params.ParamByName('cep').DataType := ftString;

    QEndereco.Prepare;

    // =========================
    // LOOP DO LOTE
    // =========================
    for I := 0 to APessoas.Count - 1 do
    begin
      // --- pessoa
      QPessoa.ParamByName('natureza').AsInteger :=
        APessoas[I].Natureza;
      QPessoa.ParamByName('documento').AsString :=
        APessoas[I].Documento;
      QPessoa.ParamByName('nome1').AsString :=
        APessoas[I].NomePrimeiro;
      QPessoa.ParamByName('nome2').AsString :=
        APessoas[I].NomeSegundo;

      QPessoa.Open;
      IdPessoa := QPessoa.FieldByName('idpessoa').AsLargeInt;
      QPessoa.Close;

      APessoas[I].Id := IdPessoa;

      // --- endereco (IMEDIATAMENTE)
      QEndereco.ParamByName('idpessoa').AsLargeInt := IdPessoa;
      QEndereco.ParamByName('cep').AsString :=
        APessoas[I].Endereco.Cep;

      QEndereco.ExecSQL;
    end;

  finally
    QPessoa.Free;
    QEndereco.Free;
  end;
end;

end.

