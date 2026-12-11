with Ada.Text_IO;

procedure AoA_09_1 is
   type Trace_ID is (Obstructed, Damaged, Vertical, Horizontal, UL, UR, LL, LR);

   type Mainboard is array (Positive range <>, Positive range <>) of Trace_ID;

   type Count_Value is mod 2 ** 64;

   type Count_Map is array (Trace_ID) of Count_Value;

   Map : constant Count_Map := (Obstructed | Damaged => 0, Vertical => 2, Horizontal => 3, UL => 5, UR => 7, LL => 11, LR => 13);

   type Neighbor_ID is (Up, Right, Down, Left);

   type Neighbor_Set is array (Neighbor_ID) of Boolean;

   function Grid_Input return Mainboard with
      Post => Grid_Input'Result'Length (1) = Grid_Input'Result'Length (2) and -- Input & examples are all square
              Grid_Input'Result'First (1) = 1 and Grid_Input'Result'First (2) = 1;

   function Grid_Input return Mainboard is
      Input : Ada.Text_IO.File_Type;
   begin -- Grid_Input
      Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_09");

      First_Line : declare
         First : constant String := Ada.Text_IO.Get_Line (Input);

         Grid : Mainboard (1 .. First'Length, 1 .. First'Length);
         Line : String (1 .. First'Length) := First;
      begin -- First_Line
         All_Lines : for I in Grid'Range (1) loop
            All_Traces : for J in Line'Range loop
               case Line (J) is
               when '#' =>
                  Grid (I, J) := Obstructed;
               when '.' =>
                  Grid (I, J) := Damaged;
               when '|' =>
                  Grid (I, J) := Vertical;
               when '-' =>
                  Grid (I, J) := Horizontal;
               when 'F' =>
                  Grid (I, J) := UL;
               when '7' =>
                  Grid (I, J) := UR;
               when 'L' =>
                  Grid (I, J) := LL;
               when 'J' =>
                  Grid (I, J) := LR;
               when others =>
                  raise Program_Error with "Invalid input " & Line (J);
               end case;
            end loop All_Traces;

            if not Ada.Text_IO.End_Of_File (Input) then
               Line := Ada.Text_IO.Get_Line (Input);
            end if;
         end loop All_Lines;

         Ada.Text_IO.Close (File => Input);

         return Grid;
      end First_Line;
   end Grid_Input;

   Grid     : Mainboard := Grid_Input;
   Finished : Boolean;
   Set      : Neighbor_Set;
   Count    : Natural;
   Total    : Count_Value := 0;
begin -- AoA_09_1
   All_Passes : loop
      Finished := True;

      All_Rows : for Y in Grid'Range (1) loop
         All_Columns : for X in Grid'Range (2) loop
            Set := (others => False);

            if Grid (Y, X) = Damaged then
               if Y > 1 and then Grid (Y - 1, X) in Vertical | UL | UR then
                  Set (Up) := True;
               end if;

               if X > 1 and then Grid (Y, X - 1) in Horizontal | UL | LL then
                  Set (Left) := True;
               end if;

               if Y < Grid'Last (1) and then Grid (Y + 1, X) in Vertical | LL | LR then
                  Set (Down) := True;
               end if;

               if X < Grid'Last (2) and then Grid (Y, X + 1) in Horizontal | UR | LR then
                  Set (Right ) := True;
               end if;
               -- Now Set shows definite connections

               Count := 0;

               Count_Definite : for B of Set loop
                  if B then
                     Count := Count + 1;
                  end if;
               end loop Count_Definite;

               if Count /= 2 then
                  if Y > 1 and then Grid (Y - 1, X) = Damaged then
                     Set (Up) := True;
                  end if;

                  if X > 1 and then Grid (Y, X - 1) = Damaged then
                     Set (Left) := True;
                  end if;

                  if Y < Grid'Last (1) and then Grid (Y + 1, X) = Damaged then
                     Set (Down) := True;
                  end if;

                  if X < Grid'Last (2) and then Grid (Y, X + 1) = Damaged then
                     Set (Right ) := True;
                  end if;
                  -- Now Set includes possible connections

                  Count := 0;

                  Count_All : for B of Set loop
                     if B then
                        Count := Count + 1;
                     end if;
                  end loop Count_All;
               end if;

               if Count = 2 then
                  if Set (Up) then
                     if Set (Right) then
                        Grid (Y, X) := LL;
                     elsif Set (Down) then
                        Grid (Y, X) := Vertical;
                     elsif Set (Left) then
                        Grid (Y, X) := LR;
                     else
                        null;
                     end if;
                  elsif Set (Right) then
                     if Set (Down) then
                        Grid (Y, X) := UL;
                     elsif Set (Left) then
                        Grid (Y, X) := Horizontal;
                     else
                        null;
                     end if;
                  elsif Set (Down) and Set (Left) then
                     Grid (Y, X) := UR;
                  else
                     null;
                  end if;

                  if Grid (Y, X) /= Damaged then
                     Finished := False;
                  end if;
               end if;
            end if;
         end loop All_Columns;
      end loop All_Rows;

      exit All_Passes when Finished;
   end loop All_Passes;

   Sum_Rows : for Y in Grid'Range (1) loop
      Sum_Columns : for X in Grid'Range (2) loop
         Total := Total + Map (Grid (Y, X) ) * (Count_Value (Y) + 1000 * Count_Value (X) - 1000);
      end loop Sum_Columns;
   end loop Sum_Rows;

   Ada.Text_IO.Put_Line (Item => Total'Image);
end AoA_09_1;
