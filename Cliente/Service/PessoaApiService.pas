unit PessoaApiService;

interface

uses
  System.JSON;

type
  TPessoaApiService = class
  private
    class function BaseUrl: string; static;
  public
    class procedure InserirPessoa(
      const ANatureza: Integer;
      const ADocumento, ANome1, ANome2, ACEP: string
    );

    class procedure AtualizarEnderecosViaCep;
    class function BuscarPessoas(const ADocumento, ANome: string): TJSONArray;
    class procedure AtualizarPessoa(AId: Int64; ANatureza: Integer;
      const ADocumento, ANome1, ANome2, ACEP: string);
    class procedure ExcluirPessoa(AId: Int64);
    class procedure InserirLote(AJsonArray: TJSONArray);
  end;

implementation

uses
  System.Net.HttpClient,
  System.SysUtils,
  System.Classes,
  System.Net.URLClient;

class function TPessoaApiService.BaseUrl: string;
begin
  Result := 'http://localhost:9000';
end;

class procedure TPessoaApiService.InserirPessoa(
  const ANatureza: Integer;
  const ADocumento, ANome1, ANome2, ACEP: string
);
var
  Http: THTTPClient;
  Json: TJSONObject;
begin
  Http := THTTPClient.Create;
  try
    Json := TJSONObject.Create;
    try
      Json.AddPair('natureza', TJSONNumber.Create(ANatureza));
      Json.AddPair('documento', ADocumento);
      Json.AddPair('nomePrimeiro', ANome1);
      Json.AddPair('nomeSegundo', ANome2);
      Json.AddPair('cep', ACEP);

      Http.Post(
        BaseUrl + '/pessoas',
        TStringStream.Create(Json.ToString, TEncoding.UTF8),
        nil,
        [TNetHeader.Create('Content-Type', 'application/json')]
      );
    finally
      Json.Free;
    end;
  finally
    Http.Free;
  end;
end;

class procedure TPessoaApiService.AtualizarEnderecosViaCep;
var
  Http: THTTPClient;
  Stream: TStringStream;
begin
  Http := THTTPClient.Create;
  try
    Stream := TStringStream.Create('', TEncoding.UTF8);
    try
      Http.Post(BaseUrl + '/enderecos/atualizar', Stream);
    finally
      Stream.Free;
    end;
  finally
    Http.Free;
  end;
end;

class function TPessoaApiService.BuscarPessoas(
  const ADocumento, ANome: string
): TJSONArray;
var
  Http: THTTPClient;
  Url: string;
begin
  Http := THTTPClient.Create;
  try
    Url := BaseUrl + '/pessoas?';

    if ADocumento <> '' then
      Url := Url + 'documento=' + ADocumento + '&';

    if ANome <> '' then
      Url := Url + 'nome=' + ANome;

    Result :=
      TJSONObject.ParseJSONValue(
        Http.Get(Url).ContentAsString(TEncoding.UTF8)
      ) as TJSONArray;
  finally
    Http.Free;
  end;
end;

class procedure TPessoaApiService.AtualizarPessoa(
  AId: Int64;
  ANatureza: Integer;
  const ADocumento, ANome1, ANome2, ACEP: string
);
var
  Http: THTTPClient;
  Json: TJSONObject;
begin
  Http := THTTPClient.Create;
  try
    Json := TJSONObject.Create;
    try
      Json.AddPair('natureza', TJSONNumber.Create(ANatureza));
      Json.AddPair('documento', ADocumento);
      Json.AddPair('nomePrimeiro', ANome1);
      Json.AddPair('nomeSegundo', ANome2);
      Json.AddPair('cep', ACEP);

      Http.Put(
        BaseUrl + '/pessoas/' + AId.ToString,
        TStringStream.Create(Json.ToString, TEncoding.UTF8),
        nil,
        [TNetHeader.Create('Content-Type', 'application/json')]
      );
    finally
      Json.Free;
    end;
  finally
    Http.Free;
  end;
end;

class procedure TPessoaApiService.ExcluirPessoa(AId: Int64);
var
  Http: THTTPClient;
begin
  Http := THTTPClient.Create;
  try
    Http.Delete(BaseUrl + '/pessoas/' + AId.ToString);
  finally
    Http.Free;
  end;
end;

class procedure TPessoaApiService.InserirLote(AJsonArray: TJSONArray);
var
  Http: THTTPClient;
  Stream: TStringStream;
begin
  Http := THTTPClient.Create;
  try
    Stream := TStringStream.Create(AJsonArray.ToString, TEncoding.UTF8);
    try
      Http.Post(
        BaseUrl + '/pessoas/lote',
        Stream,
        nil,
        [TNetHeader.Create('Content-Type', 'application/json')]
      );
    finally
      Stream.Free;
    end;
  finally
    Http.Free;
  end;
end;


end.

