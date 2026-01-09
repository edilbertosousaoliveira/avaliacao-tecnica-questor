program AvaliacaoTecnicaQuestor;

{$R 'client-db-postgres-win32.res' 'resources\client-db-postgres-win32.rc'}
{$R 'scripts-db-postgres.res' 'resources\scripts-db-postgres.rc'}

uses
  Vcl.Forms,
  Taif.connection.DatabaseType in 'source\connection\Taif.connection.DatabaseType.pas',
  Taif.connection.DatabaseProviderIntf in 'source\connection\Taif.connection.DatabaseProviderIntf.pas',
  Taif.connection.DatabaseFactory in 'source\connection\Taif.connection.DatabaseFactory.pas',
  Taif.connection.PostgresProvider in 'source\connection\Taif.connection.PostgresProvider.pas',
  Taif.connection.ConfigConnection in 'source\connection\Taif.connection.ConfigConnection.pas',
  Taif.connection.ConnectionManager in 'source\connection\Taif.connection.ConnectionManager.pas',
  Taif.connection.PostgresPhysDriverLink in 'source\connection\Taif.connection.PostgresPhysDriverLink.pas',
  Taif.connection.EntityManagerIntf in 'source\connection\Taif.connection.EntityManagerIntf.pas',
  Taif.connection.EntityManager in 'source\connection\Taif.connection.EntityManager.pas',
  Taif.container.Container in 'source\container\Taif.container.Container.pas',
  Taif.dto.ClienteQtdVendasDto in 'source\dto\Taif.dto.ClienteQtdVendasDto.pas',
  Taif.entity.Cliente in 'source\entity\Taif.entity.Cliente.pas',
  Taif.entity.CarroModelo in 'source\entity\Taif.entity.CarroModelo.pas',
  Taif.entity.Carro in 'source\entity\Taif.entity.Carro.pas',
  Taif.entity.Venda in 'source\entity\Taif.entity.Venda.pas',
  Taif.exception.Exceptions in 'source\exception\Taif.exception.Exceptions.pas',
  Taif.persistence.Attributes in 'source\persistence\Taif.persistence.Attributes.pas',
  Taif.persistence.Metadata in 'source\persistence\Taif.persistence.Metadata.pas',
  Taif.persistence.MetadataManager in 'source\persistence\Taif.persistence.MetadataManager.pas',
  Taif.repository.AbstractRepository in 'source\repository\Taif.repository.AbstractRepository.pas',
  Taif.repository.RepositoryIntf in 'source\repository\Taif.repository.RepositoryIntf.pas',
  Taif.repository.VendaRepository in 'source\repository\Taif.repository.VendaRepository.pas',
  Taif.repository.VendaRepositoryIntf in 'source\repository\Taif.repository.VendaRepositoryIntf.pas',
  Taif.repository.ClienteRepositoryIntf in 'source\repository\Taif.repository.ClienteRepositoryIntf.pas',
  Taif.repository.CarroRepositoryIntf in 'source\repository\Taif.repository.CarroRepositoryIntf.pas',
  Taif.repository.CarroModeloRepositoryIntf in 'source\repository\Taif.repository.CarroModeloRepositoryIntf.pas',
  Taif.repository.VendaItemRepositoryIntf in 'source\repository\Taif.repository.VendaItemRepositoryIntf.pas',
  Taif.repository.SorteioRepositoryIntf in 'source\repository\Taif.repository.SorteioRepositoryIntf.pas',
  Taif.repository.ClienteRepository in 'source\repository\Taif.repository.ClienteRepository.pas',
  Taif.repository.CarroRepository in 'source\repository\Taif.repository.CarroRepository.pas',
  Taif.repository.CarroModeloRepository in 'source\repository\Taif.repository.CarroModeloRepository.pas',
  Taif.repository.VendaItemRepository in 'source\repository\Taif.repository.VendaItemRepository.pas',
  Taif.repository.SorteioRepository in 'source\repository\Taif.repository.SorteioRepository.pas',
  Taif.resource.DependencyExtractorIntf in 'source\resource\Taif.resource.DependencyExtractorIntf.pas',
  Taif.resource.AbstractDependencyExtractor in 'source\resource\Taif.resource.AbstractDependencyExtractor.pas',
  Taif.resource.PostgresDependencyExtractor in 'source\resource\Taif.resource.PostgresDependencyExtractor.pas',
  Taif.resource.DatabaseDependencyExtractorFactory in 'source\resource\Taif.resource.DatabaseDependencyExtractorFactory.pas',
  Taif.resource.DatabaseDependencyExtractorManager in 'source\resource\Taif.resource.DatabaseDependencyExtractorManager.pas',
  Taif.script.SchemaVersionRepositoryIntf in 'source\script\Taif.script.SchemaVersionRepositoryIntf.pas',
  Taif.script.AbstractSchemaVersionRepository in 'source\script\Taif.script.AbstractSchemaVersionRepository.pas',
  Taif.script.PostgresSchemaVersionRepository in 'source\script\Taif.script.PostgresSchemaVersionRepository.pas',
  Taif.script.DatabaseScriptUpdaterIntf in 'source\script\Taif.script.DatabaseScriptUpdaterIntf.pas',
  Taif.script.AbstractDatabaseScriptUpdater in 'source\script\Taif.script.AbstractDatabaseScriptUpdater.pas',
  Taif.script.DatabaseScriptUpdaterManager in 'source\script\Taif.script.DatabaseScriptUpdaterManager.pas',
  Taif.script.PostgresDatabaseScriptUpdater in 'source\script\Taif.script.PostgresDatabaseScriptUpdater.pas',
  Taif.script.DatabaseScriptUpdaterFactory in 'source\script\Taif.script.DatabaseScriptUpdaterFactory.pas',
  Taif.service.AbstractService in 'source\service\Taif.service.AbstractService.pas',
  Taif.service.ClienteService in 'source\service\Taif.service.ClienteService.pas',
  Taif.service.CarroService in 'source\service\Taif.service.CarroService.pas',
  Taif.service.CarroModeloService in 'source\service\Taif.service.CarroModeloService.pas',
  Taif.service.VendaService in 'source\service\Taif.service.VendaService.pas',
  Taif.service.SorteioService in 'source\service\Taif.service.SorteioService.pas',
  Taif.service.ClienteServiceIntf in 'source\service\Taif.service.ClienteServiceIntf.pas',
  Taif.service.CarroServiceIntf in 'source\service\Taif.service.CarroServiceIntf.pas',
  Taif.service.CarroModeloServiceIntf in 'source\service\Taif.service.CarroModeloServiceIntf.pas',
  Taif.service.ServiceIntf in 'source\service\Taif.service.ServiceIntf.pas',
  Taif.service.VendaServiceIntf in 'source\service\Taif.service.VendaServiceIntf.pas',
  Taif.service.VendaItemService in 'source\service\Taif.service.VendaItemService.pas',
  Taif.service.VendaItemServiceIntf in 'source\service\Taif.service.VendaItemServiceIntf.pas',
  Taif.service.SorteioServiceIntf in 'source\service\Taif.service.SorteioServiceIntf.pas',
  Taif.util.Generators in 'source\util\Taif.util.Generators.pas',
  Taif.util.Messages in 'source\util\Taif.util.Messages.pas',
  MainView in 'source\view\MainView.pas' {FrmMainView},
  BasicWiew in 'source\view\BasicWiew.pas' {FrmBasic},
  ConfigConnectionView in 'source\view\ConfigConnectionView.pas' {FrmConfigConnection},
  DataListView in 'source\view\DataListView.pas' {FrmDataListView};

{$R *.res}

begin
//  ReportMemoryLeaksOnShutdown := True;
  Application.Initialize;

  if not TConfigConnection.Exists then
  begin
    if not TFrmConfigConnection.Execute then
      Halt;
  end;

  TDatabaseScriptUpdaterManager.UpdateDatabase;

  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFrmMainView, FrmMainView);
  Application.Run;
end.
