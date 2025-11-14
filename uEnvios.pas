unit uEnvios;

{$mode objfpc}{$H+}

interface

type
  TEnvio = record
    Codigo: string[15];
    DNI: string[10];
    Nombre: string[60];
    Ciudad: string[30];
    Estado: string[30];
    Peso: real;
    Costo: real;
  end;

  TArchivoEnvios = file of TEnvio;

const
  DIRECTORIO_ENVIO = 'datos';

{===== Archivo =====}
procedure AbrirArchivo(var A: TArchivoEnvios; const Nombre: string);
procedure CerrarArchivo(var A: TArchivoEnvios);

{===== Carga =====}
procedure CargarDesdeTeclado(var A: TArchivoEnvios);

{===== Ordenamiento =====}
procedure BurbujaPorCodigo(var A: TArchivoEnvios);

{===== Búsqueda =====}
function  BusquedaBinariaPorCodigo(var A: TArchivoEnvios; const Codigo: string; var Posicion: LongInt): boolean;

{===== Listado =====}
procedure ListadoCompleto(var A: TArchivoEnvios);

{===== Estados =====}
function  AvanzarEstado(var A: TArchivoEnvios; const Codigo: string): boolean;
function  CancelarEnvio(var A: TArchivoEnvios; const Codigo: string): boolean;

implementation

uses
  SysUtils;

function RutaArchivoEnvios(const Nombre: string): string;
var
  CarpetaBase: string;
begin
  CarpetaBase := ExpandFileName(DIRECTORIO_ENVIO);
  if not DirectoryExists(CarpetaBase) then
    ForceDirectories(CarpetaBase);
  Result := IncludeTrailingPathDelimiter(CarpetaBase) + Nombre;
end;

{===== Utilitarios internos =====}
procedure LeerPos(var A: TArchivoEnvios; Pos: LongInt; var R: TEnvio);
begin
  Seek(A, Pos); Read(A, R);
end;

procedure EscribirPos(var A: TArchivoEnvios; Pos: LongInt; const R: TEnvio);
begin
  Seek(A, Pos); Write(A, R);
end;

function CompararRegistros(const X, Y: TEnvio): integer;
begin
  if X.Codigo < Y.Codigo then exit(-1);
  if X.Codigo > Y.Codigo then exit(1);
  if X.Nombre < Y.Nombre then exit(-1);
  if X.Nombre > Y.Nombre then exit(1);
  exit(0);
end;

function SiguienteEstado(const Estado: string): string;
begin
  if Estado = 'En preparación' then exit('En camino');
  if Estado = 'En camino' then exit('En destino');
  exit(Estado);
end;

{===== Archivo =====}
procedure AbrirArchivo(var A: TArchivoEnvios; const Nombre: string);
var
  RutaCompleta: string;
begin
  RutaCompleta := RutaArchivoEnvios(Nombre);
  Assign(A, RutaCompleta);
  {$I-} Reset(A); {$I+}
  if IOResult <> 0 then Rewrite(A);
end;

procedure CerrarArchivo(var A: TArchivoEnvios);
begin
  Close(A);
end;

{===== Carga =====}
procedure CargarDesdeTeclado(var A: TArchivoEnvios);
var
  n, i: integer;
  R: TEnvio;
begin
  Rewrite(A);
  Write('Cantidad de envios: '); ReadLn(n);
  for i := 1 to n do
  begin
    Write('Codigo: ');           ReadLn(R.Codigo);
    Write('DNI: ');              ReadLn(R.DNI);
    Write('Nombre: ');           ReadLn(R.Nombre);
    Write('Ciudad: ');           ReadLn(R.Ciudad);
    R.Estado := 'En preparación';
    Write('Peso (kg): ');        ReadLn(R.Peso);
    Write('Costo ($): ');        ReadLn(R.Costo);
    Write(A, R);
  end;
end;

{===== Ordenamiento =====}
procedure BurbujaPorCodigo(var A: TArchivoEnvios);
var
  i, j: LongInt;
  R1, R2: TEnvio;
  n: LongInt;
  huboIntercambio: boolean;
begin
  n := FileSize(A);
  if n <= 1 then exit;
  for i := 0 to n - 2 do
  begin
    huboIntercambio := False;
    for j := 0 to n - 2 - i do
    begin
      LeerPos(A, j, R1);
      LeerPos(A, j+1, R2);
      if CompararRegistros(R1, R2) > 0 then
      begin
        EscribirPos(A, j,   R2);
        EscribirPos(A, j+1, R1);
        huboIntercambio := True;
      end;
    end;
    if not huboIntercambio then break;
  end;
end;

{===== Búsqueda =====}
function BusquedaBinariaPorCodigo(var A: TArchivoEnvios; const Codigo: string; var Posicion: LongInt): boolean;
var
  li, ls, m: LongInt;
  R: TEnvio;
begin
  Result := False;
  Posicion := -1;
  if FileSize(A) = 0 then exit;
  li := 0; ls := FileSize(A) - 1;
  while li <= ls do
  begin
    m := (li + ls) div 2;
    LeerPos(A, m, R);
    if R.Codigo = Codigo then
    begin
      Result := True;
      Posicion := m;
      WriteLn('Encontrado en posicion ', Posicion);
      WriteLn('Codigo: ', R.Codigo);
      WriteLn('Nombre: ', R.Nombre);
      WriteLn('DNI: ', R.DNI);
      WriteLn('Ciudad: ', R.Ciudad);
      WriteLn('Estado: ', R.Estado);
      WriteLn('Peso (kg): ', R.Peso:0:2);
      WriteLn('Costo ($): ', R.Costo:0:2);
      exit;
    end
    else if R.Codigo < Codigo then
      li := m + 1
    else
      ls := m - 1;
  end;
end;

{===== Listado =====}
procedure ListadoCompleto(var A: TArchivoEnvios);
var
  R: TEnvio;
  i, n: LongInt;
begin
  n := FileSize(A);
  for i := 0 to n - 1 do
  begin
    LeerPos(A, i, R);
    WriteLn('----------------------------------------');
    WriteLn('Codigo: ', R.Codigo);
    WriteLn('Nombre: ', R.Nombre);
    WriteLn('DNI: ', R.DNI);
    WriteLn('Ciudad: ', R.Ciudad);
    WriteLn('Estado: ', R.Estado);
    WriteLn('Peso (kg): ', R.Peso:0:2);
    WriteLn('Costo ($): ', R.Costo:0:2);
  end;
  if n > 0 then WriteLn('----------------------------------------');
end;

{===== Estados =====}
function AvanzarEstado(var A: TArchivoEnvios; const Codigo: string): boolean;
var
  pos: LongInt;
  R: TEnvio;
begin
  Result := False;
  if BusquedaBinariaPorCodigo(A, Codigo, pos) then
  begin
    LeerPos(A, pos, R);
    if (R.Estado <> 'En destino') and (R.Estado <> 'Envío Cancelado') then
    begin
      R.Estado := SiguienteEstado(R.Estado);
      EscribirPos(A, pos, R);
      Result := True;
    end;
  end;
end;

function CancelarEnvio(var A: TArchivoEnvios; const Codigo: string): boolean;
var
  pos: LongInt;
  R: TEnvio;
begin
  Result := False;
  if BusquedaBinariaPorCodigo(A, Codigo, pos) then
  begin
    LeerPos(A, pos, R);
    if R.Estado = 'En preparación' then
    begin
      R.Estado := 'Envío Cancelado';
      EscribirPos(A, pos, R);
      Result := True;
    end;
  end;
end;

end.
