with Ada.Text_IO;

procedure AoA_02_1 is
   type Waypoint_ID is (R, O, Y, G, B, V);

   type Distance_Map is array (Waypoint_ID, Waypoint_ID) of Positive;

   Step : constant Distance_Map := (R => (R => 6, O => 1, Y => 2, G => 3, B => 4, V => 5),
                                    O => (R => 5, O => 6, Y => 1, G => 2, B => 3, V => 4),
                                    Y => (R => 4, O => 5, Y => 6, G => 1, B => 2, V => 3),
                                    G => (R => 3, O => 4, Y => 5, G => 6, B => 1, V => 2),
                                    B => (R => 2, O => 3, Y => 4, G => 5, B => 6, V => 1),
                                    V => (R => 1, O => 2, Y => 3, G => 4, B => 5, V => 6) );

   Input : Ada.Text_IO.File_Type;
   Curr  : Waypoint_ID := R;
   Next  : Waypoint_ID;
   Total : Natural := 0;
begin -- AoA_02_1
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_02");

   Get_Program : declare
      Program : constant String := Ada.Text_IO.Get_Line (Input);
   begin -- Get_Line
      All_Steps : for S of Program loop
         Next := Waypoint_ID'Value (S & "");
         Total := Total + Step (Curr, Next);
         Curr := Next;
      end loop All_Steps;
   end Get_Program;

   Ada.Text_IO.Close (File => Input);
   Ada.Text_IO.Put_Line (Item => Total'Image);
end AoA_02_1;
