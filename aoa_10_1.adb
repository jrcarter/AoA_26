with Ada.Containers.Indefinite_Vectors;
with Ada.Text_IO;

procedure AoA_10_1 is
   package String_Lists is new Ada.Containers.Indefinite_Vectors (Index_Type => Positive, Element_Type => String);

   subtype Group_Row is String (1 .. 100);
   type Group_Layout is array (Positive range <>) of Group_Row;

   Robot_Y : constant := 2;

   Robot : constant Character := '@';
   Shed  : constant Character := 'S';

   function To_Group (Input : in String_Lists.Vector) return Group_Layout with
      Post => To_Group'Result'First = 1;
   -- Converts Input to a Group_Layout

   type Visit_Set is array (Positive range <>, Positive range <>) of Boolean;

   type Product_Value is mod 2 ** 64;

   function Solution (Group   : in     Group_Layout;
                      Visited : in out Visit_Set;
                      Start_X : in     Positive;
                      Start_Y : in     Positive;
                      Stop_X  : in     Positive;
                      Stop_Y  : in     Positive)
   return Natural;
   -- Returns the minimum # of steps to get from (Start_Y, Start_X) to (Stop_Y, Stop_x)

   function To_Group (Input : in String_Lists.Vector) return Group_Layout is
      Last_X : constant Positive := Input.Element (1)'Length;

      Result : Group_Layout (1 .. Input.Last_Index) := (others => (others => ' ') );
   begin -- To_Group
      Copy : for Y in Result'Range loop
         Result (Y) (1 .. Last_X) := Input.Element (Y);
      end loop Copy;

      return Result;
   end To_Group;

   function Solution (Group   : in     Group_Layout;
                      Visited : in out Visit_Set;
                      Start_X : in     Positive;
                      Start_Y : in     Positive;
                      Stop_X  : in     Positive;
                      Stop_Y  : in     Positive)
   return Natural is
      Min : Natural := Integer'Last;
   begin -- Solution
      Visited (Start_Y, Start_X) := True;

      if Start_Y = Stop_Y and Start_X = Stop_X then
         return 0;
      end if;

      Check_Y : for Y in Start_Y - 1 .. Start_Y + 1 loop
         Check_X : for X in Start_X - 1 .. Start_X + 1 loop
            if ( (Y = Start_Y and X /= Start_X) or (Y /= Start_Y and X = Start_X) ) and
               Group (Y) (X) in Robot | Shed | '.' and
               not Visited (Y, X)
            then
               Min := Integer'Min (Solution (Group, Visited, X, Y, Stop_X, Stop_Y), Min);
            end if;
         end loop Check_X;
      end loop Check_Y;

      if Min = Integer'Last then -- This is a dead end or all paths lead to dead ends
         return Min;
      end if;

      return 1 + Min;
   end Solution;

   Input   : Ada.Text_IO.File_Type;
   Sum     : Natural;
   Product : Product_Value := 1;
begin -- AoA_10_1
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_10");

   All_Groups : loop
      exit All_Groups when Ada.Text_IO.End_Of_File (Input);

      Sum := 0;

      One_Group : declare
         Dummy   : String_Lists.Vector;
         Last_X  : Positive;
         Robot_X : Positive := 1;
         Shed_X  : Positive := 1;
      begin -- One_Group
         Read_Group : loop
            exit Read_Group when Ada.Text_IO.End_Of_File (Input);

            One_Line : declare
               Line : String renames Ada.Text_IO.Get_Line (Input);
            begin -- One_Line
               exit Read_Group when Line = "";

               Dummy.Append (New_Item => Line);
            end One_Line;
         end loop Read_Group;

         Last_X := Dummy.Element (1)'Length;

         Get_Group : declare
            Group  : Group_Layout renames To_Group (Dummy);
            Shed_Y : constant Positive := Group'Last - 1;

            Found   : Boolean;
            Visited : Visit_Set (Group'Range, 1 .. Last_X) := (others => (others => False) );
         begin -- Get_Group
            All_Regions : loop
               Found := False;

               Find_Robot : for X in Robot_X .. Last_X loop
                  if Group (Robot_Y) (X) = Robot then
                     Robot_X := X;
                     Found := True;

                     exit Find_Robot;
                  end if;
               end loop Find_Robot;

               exit All_Regions when not Found;

               Found := False;

               Find_Shed : for X in Shed_X .. Last_X loop
                  if Group (Shed_Y) (X) = Shed then
                     Shed_X := X;
                     Found := True;

                     exit Find_Shed;
                  end if;
               end loop Find_Shed;

               exit All_Regions when not Found;

               Sum := Sum + Solution (Group, Visited, Robot_X, Robot_Y, Shed_X, Shed_Y);
               Robot_X := Robot_X + 1;
               Shed_X := Shed_X + 1;
            end loop All_Regions;
         end Get_Group;
      end One_Group;

      Product := Product_Value (Sum) * Product;
   end loop All_Groups;

   Ada.Text_IO.Close (File => Input);
   Ada.Text_IO.Put_Line (Item => Product'Image);
end AoA_10_1;
