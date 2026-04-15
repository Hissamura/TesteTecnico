unit PessoaRepositoryIntf;

interface

uses
  System.Generics.Collections,
  Pessoa,
  FireDAC.Comp.Client;

type
  IPessoaRepository = interface
    ['{C8A5F2B1-3A2D-4F8B-9E5A-111111111111}']

    procedure Insert(APessoa: TPessoa);
    procedure Update(APessoa: TPessoa);
    procedure Delete(AIdPessoa: Int64);

    procedure InsertBatch(APessoas: TObjectList<TPessoa>;
      AConn: TFDConnection);
  end;

implementation

end.

