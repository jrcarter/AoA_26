with Ada.Strings.Fixed;
with Ada.Text_IO;

procedure AoA_08_1 is
   Input  : Ada.Text_IO.File_Type;
   Source : String (1 .. 2000);
   Last   : Positive;
   Start  : Positive;
   Length : Positive;
begin -- AoA_08_1
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_08");

   Get_Seed : declare
      Seed_Line : constant String   := Ada.Text_IO.Get_Line (Input);
      First     : constant Positive := Ada.Strings.Fixed.Index (Seed_Line, " ") + 1;
   begin -- Get_Seed
      Last := Seed_Line'Last - First + 1;
      Source (1 .. Last) := Seed_Line (First .. Seed_Line'Last);
   end Get_Seed;

   Get_Start : declare
      Start_Line : constant String   := Ada.Text_IO.Get_Line (Input);
      First      : constant Positive := Ada.Strings.Fixed.Index (Start_Line, ":") + 2;
   begin -- Get_Start
      Start := Integer'Value (Start_Line (First .. Start_Line'Last) );
   end Get_Start;

   Get_Length : declare
      Length_Line : constant String   := Ada.Text_IO.Get_Line (Input);
      First       : constant Positive := Ada.Strings.Fixed.Index (Length_Line, ":") + 2;
   begin -- Get_Length
      Length := Integer'Value (Length_Line (First .. Length_Line'Last) );
   end Get_Length;

   Ada.Text_IO.Close (File => Input);

   All_Steps : for N in Source'Range loop
      All_Chars : for I in reverse N .. 2 * N - 1 loop
         Last := Last + 1;
         Source (Last) := Source (I);

         exit All_Steps when Last >= Start + Length - 1;
      end loop All_Chars;
   end loop All_Steps;

   Ada.Text_IO.Put_Line (Item => Source (Start .. Start + Length - 1) );
end AoA_08_1;
