with Ada.Strings.Fixed;
with Ada.Text_IO;

procedure AoA_02_2 is
   subtype Waypoint_Name is String (1 .. 1);
   type Waypoint_ID is (R, O, Y, G, B, V);

   type Distance_Map is array (Waypoint_ID, Waypoint_ID) of Positive;

   type Name_Map is array (Waypoint_ID) of Waypoint_Name;

   type Count_Map is array (Waypoint_ID) of Natural;

   Step : constant Distance_Map := (R => (R => 6, O => 1, Y => 2, G => 3, B => 4, V => 5),
                                    O => (R => 5, O => 6, Y => 1, G => 2, B => 3, V => 4),
                                    Y => (R => 4, O => 5, Y => 6, G => 1, B => 2, V => 3),
                                    G => (R => 3, O => 4, Y => 5, G => 6, B => 1, V => 2),
                                    B => (R => 2, O => 3, Y => 4, G => 5, B => 6, V => 1),
                                    V => (R => 1, O => 2, Y => 3, G => 4, B => 5, V => 6) );

   Name : constant Name_Map := (R => "r", O => "o", Y => "y", G => "g", B => "b", V => "v");

   function ID (Initial : in Character) return Waypoint_ID with Pre => Initial in 'r' | 'o' | 'y' | 'g' | 'b' | 'v';
   function ID (Initial : in Character) return Waypoint_ID is
      (Waypoint_ID'Value (Initial & "") );

   Input    : Ada.Text_IO.File_Type;
   Count    : Count_Map := (others => 0);
   Curr     : Waypoint_ID := R;
   Next     : Waypoint_ID;
   Max_Dist : Natural;
   Total    : Natural := 0;
begin -- AoA_02_2
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_02");

   Get_Program : declare
      Program : constant String := Ada.Text_IO.Get_Line (Input);
   begin -- Get_Line
      Init_Available : for S of Program loop
         Next := ID (S);
         Count (Next) := Count (Next) + 1;
      end loop Init_Available;

      All_Steps : for I in Program'Range loop
         Max_Dist := 0;

         Find_Max : for W in Waypoint_ID loop
            if Step (Curr, W) > Max_Dist and Count (W) > 0 then
               Max_Dist := Step (Curr, W);
               Next := W;
            end if;
         end loop Find_Max;

         Total := Total + Max_Dist;
         Count (Next) := Count (Next) - 1;
         Curr := Next;
      end loop All_Steps;
   end Get_Program;

   Ada.Text_IO.Close (File => Input);
   Ada.Text_IO.Put_Line (Item => Total'Image);
end AoA_02_2;
