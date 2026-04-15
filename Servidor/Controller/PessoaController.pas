unit PessoaController;

interface

type
  TPessoaController = class
  public
    class procedure RegistrarRotas;
  end;

implementation

uses
  Horse,
  System.JSON,
  System.SysUtils,
  System.Generics.Collections,
  Pessoa,
  Endereco,
  PessoaService,
  PessoaRepositoryFD,
  FDConnectionFactory,
  PessoaRepositoryIntf,
  FireDAC.Comp.Client,
  EnderecoIntegracaoThread,
  Data.DB;

class procedure TPessoaController.RegistrarRotas;
begin
  // INSERT
  THorse.Post('/pessoas',
    procedure(Req: THorseRequest; Res: THorseResponse)
    var
      Pessoa: TPessoa;
      Repo: IPessoaRepository;
      Service: TPessoaService;
      Conn: TFDConnection;
      Json: TJSONObject;
    begin
      Conn := TFDConnectionFactory.NewConnection;
      try
        Repo := TPessoaRepositoryFD.Create(Conn);
        Service := TPessoaService.Create(Repo);

        Json := Req.Body<TJSONObject>;

        Pessoa := TPessoa.Create;
        try
          Pessoa.Natureza := Json.GetValue<Integer>('natureza');
          Pessoa.Documento := Json.GetValue<string>('documento');
          Pessoa.NomePrimeiro := Json.GetValue<string>('nomePrimeiro');
          Pessoa.NomeSegundo := Json.GetValue<string>('nomeSegundo');
          Pessoa.Endereco.Cep := Json.GetValue<string>('cep');

          Service.Inserir(Pessoa);

          Res.Status(201).Send(
            TJSONObject.Create.AddPair('id', TJSONNumber.Create(Pessoa.Id))
          );
        finally
          Pessoa.Free;
        end;
      finally
        Conn.Free;
      end;
    end
  );

  // DELETE
  THorse.Delete('/pessoas/:id',
    procedure(Req: THorseRequest; Res: THorseResponse)
    var
      Id: Int64;
      Repo: IPessoaRepository;
      Service: TPessoaService;
      Conn: TFDConnection;
    begin
      Id := Req.Params['id'].ToInt64;

      Conn := TFDConnectionFactory.NewConnection;
      try
        Repo := TPessoaRepositoryFD.Create(Conn);
        Service := TPessoaService.Create(Repo);

        Service.Excluir(Id);

        Res.Status(204).Send('');
      finally
        Conn.Free;
      end;
    end
  );

  // UPDATE
  THorse.Put('/pessoas/:id',
    procedure(Req: THorseRequest; Res: THorseResponse)
    var
      Pessoa: TPessoa;
      Repo: IPessoaRepository;
      Service: TPessoaService;
      Conn: TFDConnection;
      Json: TJSONObject;
    begin
      Conn := TFDConnectionFactory.NewConnection;
      try
        Repo := TPessoaRepositoryFD.Create(Conn);
        Service := TPessoaService.Create(Repo);

        Json := Req.Body<TJSONObject>;

        Pessoa := TPessoa.Create;
        try
          Pessoa.Id := Req.Params['id'].ToInt64;
          Pessoa.Natureza := Json.GetValue<Integer>('natureza');
          Pessoa.Documento := Json.GetValue<string>('documento');
          Pessoa.NomePrimeiro := Json.GetValue<string>('nomePrimeiro');
          Pessoa.NomeSegundo := Json.GetValue<string>('nomeSegundo');
          Pessoa.Endereco.Cep := Json.GetValue<string>('cep');

          Service.Atualizar(Pessoa);

          Res.Status(200).Send('Pessoa atualizada');
        finally
          Pessoa.Free;
        end;
      finally
        Conn.Free;
      end;
    end
  );

  // INSERT EM LOTE
  THorse.Post('/pessoas/lote',
    procedure(Req: THorseRequest; Res: THorseResponse)
    var
      Lista: TObjectList<TPessoa>;
      Repo: IPessoaRepository;
      Service: TPessoaService;
      Conn: TFDConnection;
      JsonArray: TJSONArray;
      Item: TJSONObject;
      Pessoa: TPessoa;
      I: Integer;
    begin
      Conn := TFDConnectionFactory.NewConnection;
      Lista := TObjectList<TPessoa>.Create(True);
      try
        Repo := TPessoaRepositoryFD.Create(Conn);
        Service := TPessoaService.Create(Repo);

        JsonArray := Req.Body<TJSONArray>;

        for I := 0 to JsonArray.Count - 1 do
        begin
          Item := JsonArray.Items[I] as TJSONObject;

          Pessoa := TPessoa.Create;
          Pessoa.Natureza := Item.GetValue<Integer>('natureza');
          Pessoa.Documento := Item.GetValue<string>('documento');
          Pessoa.NomePrimeiro := Item.GetValue<string>('nomePrimeiro');
          Pessoa.NomeSegundo := Item.GetValue<string>('nomeSegundo');
          Pessoa.Endereco.Cep := Item.GetValue<string>('cep');

          Lista.Add(Pessoa);
        end;

        Service.InserirEmLote(Lista);

        Res.Status(201).Send(
          TJSONObject.Create.AddPair('quantidade', TJSONNumber.Create(Lista.Count))
        );
      finally
        Lista.Free;
        Conn.Free;
      end;
    end
  );

  // ATUALIZAR ENDEREÇOS VIA CEP (THREAD)
  THorse.Post('/enderecos/atualizar',
    procedure(Req: THorseRequest; Res: THorseResponse)
    begin
      TEnderecoIntegracaoThread.Executar;
      Res.Status(202).Send('Atualização iniciada');
    end
  );

  THorse.Get('/pessoas',
    procedure(Req: THorseRequest; Res: THorseResponse)
    var
      Conn: TFDConnection;
      Q: TFDQuery;
      JsonArray: TJSONArray;
      Obj: TJSONObject;
    begin
      Conn := TFDConnectionFactory.NewConnection;
      try
        Q := TFDQuery.Create(nil);
        try
          Q.Connection := Conn;
          Q.SQL.Text :=
            'select p.idpessoa, e.idendereco, p.flnatureza, p.dsdocumento, p.nmprimeiro, p.nmsegundo, e.dscep, ' +
            'i.dsuf, i.nmcidade, i.nmbairro, i.nmlogradouro, i.dscomplemento '+
            'from pessoa p ' +
            'join endereco e on e.idpessoa = p.idpessoa ' +
            'left join endereco_integracao i on e.idendereco = i.idendereco ' +
            'where ( :doc is null or p.dsdocumento like :doc ) ' +
            'and ( :nome is null or p.nmprimeiro || '' '' || p.nmsegundo ilike :nome )';

            with Q.ParamByName('doc') do
            begin
              DataType := ftString;
              if Req.Query.ContainsKey('documento') then
                AsString := '%' + Req.Query['documento'] + '%'
              else
                Clear;
            end;

            with Q.ParamByName('nome') do
            begin
              DataType := ftString;
              if Req.Query.ContainsKey('nome') then
                AsString := '%' + Req.Query['nome'] + '%'
              else
                Clear;
            end;

          Q.Open;

          JsonArray := TJSONArray.Create;

          while not Q.Eof do
          begin
            Obj := TJSONObject.Create;
            Obj.AddPair('id', TJSONNumber.Create(Q.FieldByName('idpessoa').AsLargeInt));
            Obj.AddPair('idendereco', TJSONNumber.Create(Q.FieldByName('idendereco').AsLargeInt));
            Obj.AddPair('natureza', TJSONNumber.Create(Q.FieldByName('flnatureza').AsLargeInt));
            Obj.AddPair('documento', Q.FieldByName('dsdocumento').AsString);
            Obj.AddPair('nome',
              Q.FieldByName('nmprimeiro').AsString + ' ' +
              Q.FieldByName('nmsegundo').AsString);
            Obj.AddPair('cep', Q.FieldByName('dscep').AsString);
            Obj.AddPair('uf', Q.FieldByName('dsuf').AsString);
            Obj.AddPair('cidade', Q.FieldByName('nmcidade').AsString);
            Obj.AddPair('bairro', Q.FieldByName('nmbairro').AsString);
            Obj.AddPair('logradouro', Q.FieldByName('nmlogradouro').AsString);
            Obj.AddPair('complemento', Q.FieldByName('dscomplemento').AsString);

            JsonArray.Add(Obj);
            Q.Next;
          end;

          Res.Send(JsonArray);
        finally
          Q.Free;
        end;
      finally
        Conn.Free;
      end;
    end
  );

end;

end.

