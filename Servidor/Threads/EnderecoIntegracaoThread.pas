unit EnderecoIntegracaoThread;

interface

type
  TEnderecoIntegracaoThread = class
  public
    class procedure Executar;
  end;

implementation

uses
  System.Threading,
  System.SyncObjs,
  System.JSON,
  FireDAC.Comp.Client,
  FireDAC.Comp.DataSet,
  FDConnectionFactory,
  ViaCepService,
  System.SysUtils;

var
  Semaphore: TSemaphore;

class procedure TEnderecoIntegracaoThread.Executar;
var ErroViaCep : boolean;
begin
  if Semaphore = nil then
    Semaphore := TSemaphore.Create(nil, 5, 5, ''); // máx 5 simultâneas

  TTask.Run(
    procedure
    var
      Conn: TFDConnection;
      QBusca, QUpsert: TFDQuery;
      Json: TJSONObject;
    begin
      Semaphore.Acquire;
      try
        Conn := TFDConnectionFactory.NewConnection;
        try
          QBusca := TFDQuery.Create(nil);
          QUpsert := TFDQuery.Create(nil);
          try
            QBusca.Connection := Conn;
            QBusca.SQL.Text :=
              'select e.idendereco, e.dscep ' +
              'from endereco e ' +
              'where e.dscep is not null';

            QBusca.Open;

            while not QBusca.Eof do
            begin
              Json := TViaCepService.Consultar(QBusca.FieldByName('dscep').AsString);
              try
                ErroViaCep := false;
                Json.TryGetValue<Boolean>('erro', ErroViaCep);
                if Assigned(Json) and not ErroViaCep then
                begin
                  QUpsert.Connection := Conn;
                  QUpsert.SQL.Text :=
                    'insert into endereco_integracao ' +
                    '(idendereco, dsuf, nmcidade, nmbairro, nmlogradouro, dscomplemento) ' +
                    'values (:id, :uf, :cidade, :bairro, :logradouro, :comp) ' +
                    'on conflict (idendereco) do update set ' +
                    'dsuf = excluded.dsuf, ' +
                    'nmcidade = excluded.nmcidade, ' +
                    'nmbairro = excluded.nmbairro, ' +
                    'nmlogradouro = excluded.nmlogradouro, ' +
                    'dscomplemento = excluded.dscomplemento';

                  QUpsert.ParamByName('id').AsLargeInt :=
                    QBusca.FieldByName('idendereco').AsLargeInt;

                  QUpsert.ParamByName('uf').AsString :=
                    Json.GetValue<string>('uf');

                  QUpsert.ParamByName('cidade').AsString :=
                    Json.GetValue<string>('localidade');

                  QUpsert.ParamByName('bairro').AsString :=
                    Json.GetValue<string>('bairro');

                  QUpsert.ParamByName('logradouro').AsString :=
                    Json.GetValue<string>('logradouro');

                  QUpsert.ParamByName('comp').AsString :=
                    Json.GetValue<string>('complemento');

                  QUpsert.ExecSQL;
                end;
              finally
                Json.Free;
              end;

              QBusca.Next;
            end;
          finally
            QBusca.Free;
            QUpsert.Free;
          end;
        finally
          Conn.Free;
        end;
      finally
        Semaphore.Release;
      end;
    end
  );
end;

end.

