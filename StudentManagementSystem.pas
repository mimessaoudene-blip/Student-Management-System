
program StudentManagementSystem;

{$mode objfpc}
{$H+}

uses SysUtils;

type
  TStudent = record
    ID: Integer;
    FirstName, LastName: String;
  end;

  TSubject = record
    ID: Integer;
    Name: String;
    Coefficient: Real;
  end;

  TGrade = record
    StudentID, SubjectID: Integer;
    Value: Real;
  end;

var
  Students: array of TStudent;
  Subjects: array of TSubject;
  Grades: array of TGrade;

{================ INPUT ================}

function ReadInteger(MinValue, MaxValue: Integer): Integer;
var S: String; V: Integer;
begin
  repeat
    if EOF(Input) then Halt(0);
    ReadLn(S);
    if TryStrToInt(S, V) and
       (V >= MinValue) and (V <= MaxValue) then
      Exit(V);
    WriteLn('Invalid input. Try again:');
  until False;
end;

function ReadReal(MinValue, MaxValue: Real): Real;
var S: String; V: Real; F: TFormatSettings;
begin
  F := DefaultFormatSettings;
  F.DecimalSeparator := '.';
  repeat
    if EOF(Input) then Halt(0);
    ReadLn(S);
    if TryStrToFloat(S, V, F) and
       (V >= MinValue) and (V <= MaxValue) then
      Exit(V);
    WriteLn('Invalid number. Try again:');
  until False;
end;

function ReadText: String;
var S: String;
begin
  repeat
    if EOF(Input) then Halt(0);
    ReadLn(S);
    S := Trim(S);
    if S <> '' then Exit(S);
    WriteLn('Text cannot be empty. Try again:');
  until False;
end;

{================ SEARCH ================}

function FindStudent(ID: Integer): Integer;
var I: Integer;
begin
  for I := 0 to High(Students) do
    if Students[I].ID = ID then Exit(I);
  Result := -1;
end;

function FindSubject(ID: Integer): Integer;
var I: Integer;
begin
  for I := 0 to High(Subjects) do
    if Subjects[I].ID = ID then Exit(I);
  Result := -1;
end;

function FindGrade(StudentID, SubjectID: Integer): Integer;
var I: Integer;
begin
  for I := 0 to High(Grades) do
    if (Grades[I].StudentID = StudentID) and
       (Grades[I].SubjectID = SubjectID) then
      Exit(I);
  Result := -1;
end;

{================ REMOVE ELEMENTS ================}

procedure RemoveGradeAt(Index: Integer);
var I: Integer;
begin
  if (Index < 0) or (Index > High(Grades)) then Exit;
  for I := Index to High(Grades) - 1 do
    Grades[I] := Grades[I + 1];
  SetLength(Grades, Length(Grades) - 1);
end;

procedure RemoveStudentAt(Index: Integer);
var I: Integer;
begin
  if (Index < 0) or (Index > High(Students)) then Exit;
  for I := Index to High(Students) - 1 do
    Students[I] := Students[I + 1];
  SetLength(Students, Length(Students) - 1);
end;

procedure RemoveSubjectAt(Index: Integer);
var I: Integer;
begin
  if (Index < 0) or (Index > High(Subjects)) then Exit;
  for I := Index to High(Subjects) - 1 do
    Subjects[I] := Subjects[I + 1];
  SetLength(Subjects, Length(Subjects) - 1);
end;

{================ SAVE DATA ================}



function SaveAll: Boolean;
var
  F: TextFile;
  I: Integer;
  FileOpen: Boolean;
begin
  Result := False;
  FileOpen := False;

  try
    { Save students }
    AssignFile(F, 'students.txt');
    Rewrite(F);
    FileOpen := True;

    for I := 0 to High(Students) do
    begin
      WriteLn(F, Students[I].ID);
      WriteLn(F, Students[I].FirstName);
      WriteLn(F, Students[I].LastName);
    end;

    CloseFile(F);
    FileOpen := False;

    { Save subjects }
    AssignFile(F, 'subjects.txt');
    Rewrite(F);
    FileOpen := True;

    for I := 0 to High(Subjects) do
    begin
      WriteLn(F, Subjects[I].ID);
      WriteLn(F, Subjects[I].Name);
      WriteLn(F, Subjects[I].Coefficient:0:6);
    end;

    CloseFile(F);
    FileOpen := False;

    { Save grades }
    AssignFile(F, 'grades.txt');
    Rewrite(F);
    FileOpen := True;

    for I := 0 to High(Grades) do
    begin
      WriteLn(F, Grades[I].StudentID);
      WriteLn(F, Grades[I].SubjectID);
      WriteLn(F, Grades[I].Value:0:6);
    end;

    CloseFile(F);
    FileOpen := False;

    Result := True;

  except
    on E: Exception do
    begin
      WriteLn('SAVE ERROR: ', E.Message);
      WriteLn('Data could not be saved.');

      if FileOpen then
      begin
        {$I-}
        CloseFile(F);
        {$I+}
        FileOpen := False;
      end;
    end;
  end;
end;



{================ LOAD DATA ================}

procedure LoadAll;
var
  F: TextFile;
  S: TStudent;
  Sub: TSubject;
  G: TGrade;
  FileOpen: Boolean;
begin
  SetLength(Students, 0);
  SetLength(Subjects, 0);
  SetLength(Grades, 0);

  WriteLn('========== LOADING DATA ==========');

  { Load students }
  if FileExists('students.txt') then
  begin
    FileOpen := False;
    try
      AssignFile(F, 'students.txt');
      Reset(F);
      FileOpen := True;

      while not EOF(F) do
      begin
        ReadLn(F, S.ID);
        ReadLn(F, S.FirstName);
        ReadLn(F, S.LastName);

        SetLength(Students, Length(Students) + 1);
        Students[High(Students)] := S;
      end;

      CloseFile(F);
      FileOpen := False;
    except
      on E: Exception do
      begin
        if FileOpen then
        begin
          {$I-}
          CloseFile(F);
          {$I+}
          FileOpen := False;
        end;

        SetLength(Students, 0);
        WriteLn('STUDENT LOAD ERROR: ', E.Message);
      end;
    end;
  end
  else
    WriteLn('students.txt not found.');

  { Load subjects }
  if FileExists('subjects.txt') then
  begin
    FileOpen := False;
    try
      AssignFile(F, 'subjects.txt');
      Reset(F);
      FileOpen := True;

      while not EOF(F) do
      begin
        ReadLn(F, Sub.ID);
        ReadLn(F, Sub.Name);
        ReadLn(F, Sub.Coefficient);

        SetLength(Subjects, Length(Subjects) + 1);
        Subjects[High(Subjects)] := Sub;
      end;

      CloseFile(F);
      FileOpen := False;
    except
      on E: Exception do
      begin
        if FileOpen then
        begin
          {$I-}
          CloseFile(F);
          {$I+}
          FileOpen := False;
        end;

        SetLength(Subjects, 0);
        WriteLn('SUBJECT LOAD ERROR: ', E.Message);
      end;
    end;
  end
  else
    WriteLn('subjects.txt not found.');

  { Load grades }
  if FileExists('grades.txt') then
  begin
    FileOpen := False;
    try
      AssignFile(F, 'grades.txt');
      Reset(F);
      FileOpen := True;

      while not EOF(F) do
      begin
        ReadLn(F, G.StudentID);
        ReadLn(F, G.SubjectID);
        ReadLn(F, G.Value);

        SetLength(Grades, Length(Grades) + 1);
        Grades[High(Grades)] := G;
      end;

      CloseFile(F);
      FileOpen := False;
    except
      on E: Exception do
      begin
        if FileOpen then
        begin
          {$I-}
          CloseFile(F);
          {$I+}
          FileOpen := False;
        end;

        SetLength(Grades, 0);
        WriteLn('GRADE LOAD ERROR: ', E.Message);
      end;
    end;
  end
  else
    WriteLn('grades.txt not found.');

  WriteLn('Loaded students: ', Length(Students));
  WriteLn('Loaded subjects: ', Length(Subjects));
  WriteLn('Loaded grades: ', Length(Grades));

  if (Length(Students) = 0) and
     (Length(Subjects) = 0) and
     (Length(Grades) = 0) then
    WriteLn('No data loaded.')
  else
    WriteLn('Data loading completed.');

  WriteLn('==================================');
end;



{================ STUDENTS ================}


procedure AddStudent;
var
  S: TStudent;
begin
  WriteLn('Student ID:');
  S.ID := ReadInteger(1, 1000000000);

  if FindStudent(S.ID) <> -1 then
  begin
    WriteLn('This ID already exists.');
    Exit;
  end;

  WriteLn('First name:');
  S.FirstName := ReadText;

  WriteLn('Last name:');
  S.LastName := ReadText;

  SetLength(Students, Length(Students) + 1);
  Students[High(Students)] := S;

  if SaveAll then
    WriteLn('Student added successfully.')
  else
    WriteLn('Student added, but saving failed.');
end;


procedure DisplayStudents;
var I: Integer;
begin
  WriteLn('========== STUDENTS ==========');

  if Length(Students) = 0 then
  begin
    WriteLn('No students found.');
    Exit;
  end;

  for I := 0 to High(Students) do
    WriteLn('ID: ', Students[I].ID,
      ' | Name: ', Students[I].FirstName, ' ',
      Students[I].LastName);
end;

procedure SearchStudent;
var ID, I: Integer;
begin
  WriteLn('Enter student ID:');
  ID := ReadInteger(1, 1000000000);
  I := FindStudent(ID);

  if I = -1 then
    WriteLn('Student not found.')
  else
    WriteLn('Found: ', Students[I].FirstName, ' ',
      Students[I].LastName);
end;

procedure ModifyStudent;
var ID, I: Integer;
begin
  WriteLn('Enter student ID:');
  ID := ReadInteger(1, 1000000000);
  I := FindStudent(ID);

  if I = -1 then
  begin
    WriteLn('Student not found.');
    Exit;
  end;

  WriteLn('New first name:');
  Students[I].FirstName := ReadText;

  WriteLn('New last name:');
  Students[I].LastName := ReadText;

  if SaveAll then
  WriteLn('Student updated successfully.')
  else
  WriteLn('Student added, but saving failed.');
  end;

procedure DeleteStudent;
var ID, I, J: Integer;
begin
  WriteLn('Enter student ID:');
  ID := ReadInteger(1, 1000000000);
  I := FindStudent(ID);

  if I = -1 then
  begin
    WriteLn('Student not found.');
    Exit;
  end;

  for J := High(Grades) downto 0 do
    if Grades[J].StudentID = ID then
      RemoveGradeAt(J);

  RemoveStudentAt(I);
  if SaveAll then
  WriteLn('Student and related grades deleted successfully..')
  else
  WriteLn('Student added, but saving failed.');
end;

procedure StudentMenu;
var Choice: Integer;
begin
  repeat
    WriteLn;
    WriteLn('========== STUDENT MANAGEMENT ==========');
    WriteLn('1. Add student');
    WriteLn('2. Display students');
    WriteLn('3. Search student');
    WriteLn('4. Modify student');
    WriteLn('5. Delete student');
    WriteLn('0. Return');

    Choice := ReadInteger(0, 5);

    case Choice of
      1: AddStudent;
      2: DisplayStudents;
      3: SearchStudent;
      4: ModifyStudent;
      5: DeleteStudent;
    end;
  until Choice = 0;
end;

{================ SUBJECTS ================}

procedure AddSubject;
var S: TSubject;
begin
  WriteLn('Subject ID:');
  S.ID := ReadInteger(1, 1000000000);

  if FindSubject(S.ID) <> -1 then
  begin
    WriteLn('This ID already exists.');
    Exit;
  end;

  WriteLn('Subject name:');
  S.Name := ReadText;

  WriteLn('Coefficient:');
  S.Coefficient := ReadReal(0.01, 1000);

  SetLength(Subjects, Length(Subjects) + 1);
  Subjects[High(Subjects)] := S;

if SaveAll then
  WriteLn('Subject added successfully.')
else
  WriteLn('Subject added, but saving failed.');
  end;

procedure DisplaySubjects;
var I: Integer;
begin
  WriteLn('========== SUBJECTS ==========');

  if Length(Subjects) = 0 then
  begin
    WriteLn('No subjects found.');
    Exit;
  end;

  for I := 0 to High(Subjects) do
    WriteLn('ID: ', Subjects[I].ID,
      ' | Name: ', Subjects[I].Name,
      ' | Coefficient: ', Subjects[I].Coefficient:0:2);
end;

procedure SearchSubject;
var ID, I: Integer;
begin
  WriteLn('Enter subject ID:');
  ID := ReadInteger(1, 1000000000);
  I := FindSubject(ID);

  if I = -1 then
    WriteLn('Subject not found.')
  else
    WriteLn('Found: ', Subjects[I].Name,
      ' | Coefficient: ', Subjects[I].Coefficient:0:2);
end;

procedure ModifySubject;
var ID, I: Integer;
begin
  WriteLn('Enter subject ID:');
  ID := ReadInteger(1, 1000000000);
  I := FindSubject(ID);

  if I = -1 then
  begin
    WriteLn('Subject not found.');
    Exit;
  end;

  WriteLn('New subject name:');
  Subjects[I].Name := ReadText;

  WriteLn('New coefficient:');
  Subjects[I].Coefficient := ReadReal(0.01, 1000);

  if SaveAll then
  WriteLn('Subject updated successfully.')
  else
  WriteLn('Student added, but saving failed.');
end;

procedure DeleteSubject;
var ID, I, J: Integer;
begin
  WriteLn('Enter subject ID:');
  ID := ReadInteger(1, 1000000000);
  I := FindSubject(ID);

  if I = -1 then
  begin
    WriteLn('Subject not found.');
    Exit;
  end;

  for J := High(Grades) downto 0 do
    if Grades[J].SubjectID = ID then
      RemoveGradeAt(J);

  RemoveSubjectAt(I);
  if SaveAll then
  WriteLn('Subject and related grades deleted successfully..')
  else
  WriteLn('Student added, but saving failed.');
end;

procedure SubjectMenu;
var Choice: Integer;
begin
  repeat
    WriteLn;
    WriteLn('========== SUBJECT MANAGEMENT ==========');
    WriteLn('1. Add subject');
    WriteLn('2. Display subjects');
    WriteLn('3. Search subject');
    WriteLn('4. Modify subject');
    WriteLn('5. Delete subject');
    WriteLn('0. Return');

    Choice := ReadInteger(0, 5);

    case Choice of
      1: AddSubject;
      2: DisplaySubjects;
      3: SearchSubject;
      4: ModifySubject;
      5: DeleteSubject;
    end;
  until Choice = 0;
end;

{================ GRADES ================}

procedure AddGrade;
var
  StudentID, SubjectID: Integer;
  G: TGrade;
begin
  WriteLn('Student ID:');
  StudentID := ReadInteger(1, 1000000000);

  if FindStudent(StudentID) = -1 then
  begin
    WriteLn('Student does not exist.');
    Exit;
  end;

  WriteLn('Subject ID:');
  SubjectID := ReadInteger(1, 1000000000);

  if FindSubject(SubjectID) = -1 then
  begin
    WriteLn('Subject does not exist.');
    Exit;
  end;

  if FindGrade(StudentID, SubjectID) <> -1 then
  begin
    WriteLn('Grade already exists.');
    Exit;
  end;

  WriteLn('Grade (0 to 20):');
  G.Value := ReadReal(0, 20);
  G.StudentID := StudentID;
  G.SubjectID := SubjectID;

  SetLength(Grades, Length(Grades) + 1);
  Grades[High(Grades)] := G;

  if SaveAll then
    WriteLn('Grade added successfully.')
  else
    WriteLn('Grade added, but saving failed.');
end;
procedure DisplayGrades;
var I, S, Sub: Integer;
begin
  WriteLn('========== GRADES ==========');

  if Length(Grades) = 0 then
  begin
    WriteLn('No grades found.');
    Exit;
  end;

  for I := 0 to High(Grades) do
  begin
    S := FindStudent(Grades[I].StudentID);
    Sub := FindSubject(Grades[I].SubjectID);

    if (S <> -1) and (Sub <> -1) then
      WriteLn(Students[S].FirstName, ' ',
        Students[S].LastName, ' | ',
        Subjects[Sub].Name, ' | Grade: ',
        Grades[I].Value:0:2, '/20');
  end;
end;

procedure SearchGrades;
var ID, I, Sub: Integer;
begin
  WriteLn('Enter student ID:');
  ID := ReadInteger(1, 1000000000);

  if FindStudent(ID) = -1 then
  begin
    WriteLn('Student not found.');
    Exit;
  end;

  WriteLn('Grades of student ', ID, ':');

  for I := 0 to High(Grades) do
    if Grades[I].StudentID = ID then
    begin
      Sub := FindSubject(Grades[I].SubjectID);
      if Sub <> -1 then
        WriteLn(Subjects[Sub].Name, ': ',
          Grades[I].Value:0:2, '/20');
    end;
end;

procedure ModifyGrade;
var StudentID, SubjectID, I: Integer;
begin
  WriteLn('Student ID:');
  StudentID := ReadInteger(1, 1000000000);

  WriteLn('Subject ID:');
  SubjectID := ReadInteger(1, 1000000000);

  I := FindGrade(StudentID, SubjectID);

  if I = -1 then
  begin
    WriteLn('Grade not found.');
    Exit;
  end;

  WriteLn('New grade (0 to 20):');
  Grades[I].Value := ReadReal(0, 20);

  if SaveAll then
  WriteLn('Grade updated successfully.')
  else
  WriteLn('Student added, but saving failed.');
end;

procedure DeleteGrade;
var StudentID, SubjectID, I: Integer;
begin
  WriteLn('Student ID:');
  StudentID := ReadInteger(1, 1000000000);

  WriteLn('Subject ID:');
  SubjectID := ReadInteger(1, 1000000000);

  I := FindGrade(StudentID, SubjectID);

  if I = -1 then
  begin
    WriteLn('Grade not found.');
    Exit;
  end;

  RemoveGradeAt(I);
  if SaveAll then
  WriteLn('Grade deleted successfully.')
  else
  WriteLn('Student added, but saving failed.');
end;

procedure GradeMenu;
var Choice: Integer;
begin
  repeat
    WriteLn;
    WriteLn('========== GRADE MANAGEMENT ==========');
    WriteLn('1. Add grade');
    WriteLn('2. Display all grades');
    WriteLn('3. Search grades by student');
    WriteLn('4. Modify grade');
    WriteLn('5. Delete grade');
    WriteLn('0. Return');

    Choice := ReadInteger(0, 5);

    case Choice of
      1: AddGrade;
      2: DisplayGrades;
      3: SearchGrades;
      4: ModifyGrade;
      5: DeleteGrade;
    end;
  until Choice = 0;
end;

{================ AVERAGES ================}

function CalculateAverage(StudentID: Integer): Real;
var I, Sub: Integer; Total, Coeff: Real;
begin
  Total := 0;
  Coeff := 0;

  for I := 0 to High(Grades) do
    if Grades[I].StudentID = StudentID then
    begin
      Sub := FindSubject(Grades[I].SubjectID);

      if Sub <> -1 then
      begin
        Total := Total + Grades[I].Value *
          Subjects[Sub].Coefficient;
        Coeff := Coeff + Subjects[Sub].Coefficient;
      end;
    end;

  if Coeff = 0 then Result := -1
  else Result := Total / Coeff;
end;

procedure DisplayStudentAverages;
var I: Integer; A: Real;
begin
  WriteLn('========== STUDENT AVERAGES ==========');

  for I := 0 to High(Students) do
  begin
    A := CalculateAverage(Students[I].ID);

    if A < 0 then
      WriteLn(Students[I].FirstName, ' ',
        Students[I].LastName, ': No grades')
    else
      WriteLn(Students[I].FirstName, ' ',
        Students[I].LastName, ': ', A:0:2, '/20');
  end;
end;

procedure SortStudents(Ascending: Boolean);
var
  I, J: Integer;
  Temp: TStudent;
  A, B: Real;
  Swap: Boolean;
begin
  for I := 0 to High(Students) - 1 do
    for J := 0 to High(Students) - I - 1 do
    begin
      A := CalculateAverage(Students[J].ID);
      B := CalculateAverage(Students[J + 1].ID);

      if Ascending then Swap := A > B
      else Swap := A < B;

      if (A < 0) and (B >= 0) then Swap := False;
      if (A >= 0) and (B < 0) then Swap := True;

      if Swap then
      begin
        Temp := Students[J];
        Students[J] := Students[J + 1];
        Students[J + 1] := Temp;
      end;
    end;

  DisplayStudentAverages;
end;

procedure AverageMenu;
var Choice: Integer;
begin
  repeat
    WriteLn;
    WriteLn('========== AVERAGES ==========');
    WriteLn('1. Display student averages');
    WriteLn('2. Sort ascending');
    WriteLn('3. Sort descending');
    WriteLn('0. Return');

    Choice := ReadInteger(0, 3);

    case Choice of
      1: DisplayStudentAverages;
      2: SortStudents(True);
      3: SortStudents(False);
    end;
  until Choice = 0;
end;

{================ STATISTICS ================}

procedure DisplayStatistics;
var
  I, SuccessCount, FailedCount, GradedCount: Integer;
  HighestStudent, LowestStudent: Integer;
  A, Total, Highest, Lowest: Real;
begin
  Total := 0;
  SuccessCount := 0;
  FailedCount := 0;
  GradedCount := 0;
  Highest := -1;
  Lowest := 21;
  HighestStudent := -1;
  LowestStudent := -1;

  for I := 0 to High(Students) do
  begin
    A := CalculateAverage(Students[I].ID);

    if A >= 0 then
    begin
      Inc(GradedCount);
      Total := Total + A;

      if A >= 10 then Inc(SuccessCount)
      else Inc(FailedCount);

      if A > Highest then
      begin
        Highest := A;
        HighestStudent := I;
      end;

      if A < Lowest then
      begin
        Lowest := A;
        LowestStudent := I;
      end;
    end;
  end;

  WriteLn('========== CLASS STATISTICS ==========');
  WriteLn('Total students: ', Length(Students));
  WriteLn('Total subjects: ', Length(Subjects));
  WriteLn('Total grades: ', Length(Grades));
  WriteLn('Students with grades: ', GradedCount);
  WriteLn('Students without grades: ',
    Length(Students) - GradedCount);

  if GradedCount > 0 then
  begin
    WriteLn('Class average: ', Total / GradedCount:0:2);
    WriteLn('Highest average: ', Highest:0:2);

    WriteLn('Student: ',
      Students[HighestStudent].FirstName, ' ',
      Students[HighestStudent].LastName);

    WriteLn('Lowest average: ', Lowest:0:2);

    WriteLn('Student: ',
      Students[LowestStudent].FirstName, ' ',
      Students[LowestStudent].LastName);

    WriteLn('Successful students: ', SuccessCount);
    WriteLn('Failed students: ', FailedCount);

    WriteLn('Success rate: ',
      SuccessCount / GradedCount * 100:0:2, '%');
  end
  else
    WriteLn('No grades available for statistics.');

  WriteLn('======================================');
end;

procedure StatisticsMenu;
var Choice: Integer;
begin
  repeat
    WriteLn;
    WriteLn('========== STATISTICS ==========');
    WriteLn('1. Display class statistics');
    WriteLn('0. Return to main menu');

    Choice := ReadInteger(0, 1);

    if Choice = 1 then DisplayStatistics;
  until Choice = 0;
end;

{================ MAIN PROGRAM ================}

var MainChoice: Integer;

begin
  LoadAll;

  repeat
    WriteLn;
    WriteLn('======================================');
    WriteLn('       STUDENT MANAGEMENT SYSTEM');
    WriteLn('======================================');
    WriteLn('1. Student Management');
    WriteLn('2. Subject Management');
    WriteLn('3. Grade Management');
    WriteLn('4. Averages and Sorting');
    WriteLn('5. Statistics');
    WriteLn('0. Exit');
    WriteLn('Choose an option:');

    MainChoice := ReadInteger(0, 5);

    case MainChoice of
      1: StudentMenu;
      2: SubjectMenu;
      3: GradeMenu;
      4: AverageMenu;
      5: StatisticsMenu;
    end;

  until MainChoice = 0;
if SaveAll then
  WriteLn('Final data saved successfully.');

WriteLn('Program terminated.');
end.

  