program GestionEnvios;

{$mode objfpc}{$H+}

uses
  uEnvios;

var
  A: TArchivoEnvios;
  opcion: integer;
  codigo: string;
  pos: LongInt;
  ok: boolean;

procedure Pausa;
begin
  WriteLn; Write('Enter para continuar...'); ReadLn;
end;

procedure Menu;
begin
  WriteLn('========================================');
  WriteLn('  Envíos Exprés - Gestión del día');
  WriteLn('========================================');
  WriteLn('1) Cargar envios');
  WriteLn('2) Ordenar por codigo');
  WriteLn('3) Buscar por codigo (binaria)');
  WriteLn('4) Listado completo');
  WriteLn('5) Avanzar estado');
  WriteLn('6) Cancelar envio');
  WriteLn('0) Salir');
  Write('Opcion: ');
end;

begin
  AbrirArchivo(A, 'envios.dat');
  repeat
    Menu; ReadLn(opcion); WriteLn;
    case opcion of
      1: begin
           CargarDesdeTeclado(A);
           WriteLn('Cargado.');
           Pausa;
         end;
      2: begin
           BurbujaPorCodigo(A);
           WriteLn('Ordenado.');
           Pausa;
         end;
      3: begin
           Write('Codigo a buscar: '); ReadLn(codigo);
           ok := BusquedaBinariaPorCodigo(A, codigo, pos);
           if not ok then
             WriteLn('No encontrado.');
           Pausa;
         end;
      4: begin
           ListadoCompleto(A);
           Pausa;
         end;
      5: begin
           Write('Codigo a avanzar: '); ReadLn(codigo);
           if AvanzarEstado(A, codigo) then
             WriteLn('Estado actualizado.')
           else
             WriteLn('No se pudo actualizar.');
           Pausa;
         end;
      6: begin
           Write('Codigo a cancelar: '); ReadLn(codigo);
           if CancelarEnvio(A, codigo) then
             WriteLn('Envío cancelado.')
           else
             WriteLn('No se pudo cancelar (solo si esta en "En preparación").');
           Pausa;
         end;
    end;
    WriteLn;
  until opcion = 0;
  CerrarArchivo(A);
end.
