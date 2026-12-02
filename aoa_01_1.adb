-- I sort of cheated on this. This program just creates a file containing all the IDs in the input with their counts
-- I then ran that file through
--    sort -k2
-- and piped the result into "tail" to see the most common IDs, and used a calculator to get the product of the 3 most common IDs
-- This gave me access to the 2nd part of the problem, which can be solved with the same output file run through "sort -k2"
-- piped into "head"

with Ada.Text_IO;

procedure AoA_01_1 is
   type ID_Value is range 100 .. 999;
   type Count_Map is array (ID_Value) of Natural;
   
   Input  : Ada.Text_IO.File_Type;
   Output : Ada.Text_IO.File_Type;
   ID     : ID_Value;
   Count  : Count_Map := (others => 0);
begin -- AoA_01_1
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_01");
   
   Read : loop
      exit Read when Ada.Text_IO.End_Of_File (Input);
      
      One_Line : declare
         Line : constant String := Ada.Text_IO.Get_Line (Input);
      begin -- One_Line
         ID := ID_Value'Value (Line);
         Count (ID) := Count (ID) + 1;
      exception -- One_Line
      when others =>
         Ada.Text_IO.Put_Line (Item => "Invalid ID " & Line);
      end One_Line;
   end loop Read;
   
   Ada.Text_IO.Close (File => Input);
   Ada.Text_IO.Create (File => Output, Name => "output_01_1");
   
   Dump : for I in Count'Range loop
      if Count (I) > 0 then
         Ada.Text_IO.Put_Line (File => Output, Item => I'Image & Count (I)'Image);
      end if;
   end loop Dump;
   
   Ada.Text_IO.Close (File => Output);
end AoA_01_1;
