with Ada.Text_IO; use Ada.Text_IO;
with Ada.Command_Line; use Ada.Command_Line;

procedure Main is
   Input, Output : File_Type;
   Quote : constant Character := Character'Val (34);
   Tab : constant Character := Character'Val (9);

   procedure Write_Field (Value : String) is
   begin
      Put (Output, Quote);
      for C of Value loop
         if C = Quote then
            Put (Output, Quote);
         end if;
         Put (Output, C);
      end loop;
      Put (Output, Quote);
   end Write_Field;

   procedure Convert_Row (Row : String) is
      Start : Positive := Row'First;
   begin
      for I in Row'Range loop
         if Row (I) = Tab then
            Write_Field (Row (Start .. I - 1));
            Put (Output, ',');
            Start := I + 1;
         end if;
      end loop;
      Write_Field (Row (Start .. Row'Last));
      New_Line (Output);
   end Convert_Row;
begin
   if Argument_Count /= 2 then
      Put_Line (Standard_Error, "Usage: tsv_to_csv INPUT OUTPUT");
      Set_Exit_Status (Failure);
      return;
   end if;
   Open (Input, In_File, Argument (1));
   Create (Output, Out_File, Argument (2));
   while not End_Of_File (Input) loop
      Convert_Row (Get_Line (Input));
   end loop;
   Close (Input);
   Close (Output);
end Main;
