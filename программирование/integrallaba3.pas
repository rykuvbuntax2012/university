program Console;
uses crt;

const
  UP = #38;
  DOWN = #40;
  ENTER = #13;
  ESC = #27;
  MenuCount = 7;

var
  menuItems: array[1..MenuCount] of string;
  selected, n: integer;
  ch: char;
  running: boolean;
  a, b, integral1, integral2: real;
  limitsReady, exactReady, numericalReady: boolean;

procedure Menu(current: integer);
begin
  ClrScr;
  Writeln('Меню');
  Writeln('Используй клавиши UP/DOWN и ENTER для выбора, ESC для выхода.');
  Writeln('Функция: f(x) = x^3 +  (-1) * x^2 + (-1) * x + 1. Корни: x = -1 и x = 1 (двойной).');
  Writeln;

  for var i := 1 to MenuCount do
    if i = current then
    begin
      TextColor(Cyan);
      Writeln('> ', menuItems[i]);
      TextColor(White);
    end
    else
      Writeln('  ', menuItems[i]);
end;

function proverka_number(value: real): boolean;
begin
  Result := Abs(value) < System.Double.PositiveInfinity;
end;

function StrToNum(line: string; var value: real): boolean;
begin
  Result := TryStrToReal(line.Replace(',', '.'), value) and proverka_number(value);
end;

procedure limits;
begin
  Writeln('Введи два предела через пробел. Оба должны быть не меньше -1.');
  Writeln('Пустая строка отменяет ввод.');

  var newLeft, newRight: real;
  repeat
    Write('Пределы: ');
    var line := ReadString;
    if System.String.IsNullOrWhiteSpace(line) then exit;

    var parts := line.ToWords(' '#9);
    if parts.Length = 2 then
      if StrToNum(parts[0], newLeft) and StrToNum(parts[1], newRight)
        and (newLeft >= -1) and (newRight >= -1) then break;

    Writeln('Введи два конечных числа не меньше -1.');
  until false;

  a := Min(newLeft, newRight);
  b := Max(newLeft, newRight);
  limitsReady := true;
  exactReady := false;
  numericalReady := false;
  Writeln('Пределы сохранены. a = ', a, ', b = ', b);
end;

procedure Pryamoygol;
begin
  Writeln('Введи количество прямоугольников. Пустая строка отменяет ввод.');
  repeat
    Write('n = ');
    var line := ReadString;
    if System.String.IsNullOrWhiteSpace(line) then exit;

    var newCount: integer;
    if TryStrToInt(line.Trim, newCount) and (newCount > 0) then
    begin
      n := newCount;
      numericalReady := false;
      Writeln('Количество прямоугольников сохранено.');
      exit;
    end;

    Writeln('Введи целое число больше нуля.');
  until false;
end;

function funcy(x: real): real;
begin
  Result := x*x*x - x*x - x + 1;
end;

function Primitive(x: real): real;
begin
  Result := x*x*x*x/4 - x*x*x/3 - x*x/2 + x;
end;

procedure CalculateIntegral(x1, x2: real);
begin
  if not limitsReady then
  begin
    Writeln('Сначала введи пределы.');
    exit;
  end;

  if x1 = x2 then
    integral1 := 0
  else
    integral1 := Primitive(x2) - Primitive(x1);

  exactReady := proverka_number(integral1);
  if exactReady then
    Writeln('Точное значение интеграла: ', integral1:0:15)
  else
    Writeln('Значение выходит за пределы.');
end;

function integral_pryamoygol(count: integer; x1, x2: real): real;
begin
  var h := (x2 - x1) / count;
  if h = 0 then exit(0);

  var sum := 0.0;
  for var i := 1 to count do
    sum := sum + funcy(x1 + i*h);
  Result := h * sum;
end;

procedure integral_num(count: integer; x1, x2: real);
begin
  if not limitsReady or (count <= 0) then
  begin
    Writeln('Сначала введи пределы и количество прямоугольников.');
    exit;
  end;

  integral2 := integral_pryamoygol(count, x1, x2);
  numericalReady := proverka_number(integral2);
  if numericalReady then
    Writeln('Приближённое значение интеграла: ', integral2:0:8)
  else
    Writeln('Значение выходит за пределы.');
end;

procedure PrintError(relative: boolean);
begin
  if not (exactReady and numericalReady) then
  begin
    Writeln('Сначала выполни расчёты в пунктах 2 и 4.');
    exit;
  end;

  var error := Abs(integral1 - integral2);
  if not relative then
    Writeln('Абсолютная погрешность: ', error:0:15)
  else if integral1 = 0 then
    Writeln('Относительная погрешность не определена при точном значении 0.')
  else
    Writeln('Относительная погрешность: ', error / Abs(integral1) * 100:0:2, '%');
end;

procedure CalculateError;
begin
  PrintError(false);
end;

procedure CalculateErrorOtns;
begin
  PrintError(true);
end;

begin
  menuItems[1] := 'Ввод предела';
  menuItems[2] := 'Счёт интеграла';
  menuItems[3] := 'Количество прямоугольников';
  menuItems[4] := 'Вычисление численным методом';
  menuItems[5] := 'Абсолютная погрешность';
  menuItems[6] := 'Относительная погрешность';
  menuItems[7] := 'Выход';

  selected := 1;
  running := true;

  while running do
  begin
    Menu(selected);
    ch := ReadKey;

    if ch = #0 then
    begin
      ch := ReadKey;
      if ch = UP then
      begin
        if selected > 1 then Dec(selected) else selected := MenuCount;
      end
      else if ch = DOWN then
      begin
        if selected < MenuCount then Inc(selected) else selected := 1;
      end;
    end
    else if ch = ENTER then
    begin
      ClrScr;
      Writeln('Вы выбрали: ', menuItems[selected]);
      case selected of
        1: limits;
        2: CalculateIntegral(a, b);
        3: Pryamoygol;
        4: integral_num(n, a, b);
        5: CalculateError;
        6: CalculateErrorOtns;
        7: running := false;
      end;

      if running then
      begin
        Writeln('Нажми любую клавишу для продолжения.');
        if ReadKey = #0 then ReadKey;
      end;
    end
    else if ch = ESC then
      running := false;
  end;

  ClrScr;
  Writeln('Программа завершена.');
end.