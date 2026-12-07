with Ada.Containers.Ordered_Maps;
with Ada.Strings.Fixed;
with Ada.Text_IO;
with PragmARC.Math;

procedure AoA_06_1 is
   type Light_ID_Base is range 0 .. 2026;
   subtype Light_ID is Light_ID_Base range 1 .. Light_ID_Base'Last;

   type ID_List is array (Positive range <>) of Light_ID_Base;
   type ID_Info is record
      Count : Natural          := 0;             -- # of destinations reachable from this ID
      Dest  : ID_List (1 .. 4) := (others => 0); -- Destinations reachable from this ID
   end record;

   function Equal (Left : in ID_Info; Right : in ID_Info) return Boolean is
      (Left.Dest (1 .. Left.Count) = Right.Dest (1 .. Right.Count) );

   package ID_Maps is new Ada.Containers.Ordered_Maps (Key_Type => Light_ID, Element_Type => ID_Info, "=" => Equal);

   procedure Add (Map : in out ID_Maps.Map; Dest : in Light_ID; To : in Light_ID) with
      Post => Map.Contains (To);
   -- and then given Info : ID_Info := Map.Element (To) => for some I in 1 .. Info.Count => Info.Dest (I) = Dest

   procedure Find_Corner (Map : in ID_Maps.Map; ID : out Light_ID; Info : out ID_Info);
   -- Finds an ID_Info in Map with Count = 2

   procedure Del_Dest (Map : in out ID_Maps.Map; Dest : in Light_ID; Source : in Light_ID);
   -- Removes Dest from the destinations for Source

   procedure Find_Edge (Map : in ID_Maps.Map; Ring : in ID_List; ID : in out Light_ID; Info : in out ID_Info);
   -- Finds a destination in Info that is not in Ring and has Count < 4
   -- Sets ID to that destination and Info to its information
   -- If no such destination exists, ID is unchanged

   procedure Add (Map : in out ID_Maps.Map; Dest : in Light_ID; To : in Light_ID) is
      Info : ID_Info;
   begin -- Add
      if not Map.Contains (To) then
         Map.Insert (Key => To, New_Item => (Count => 1, Dest => (1 => Dest, others => 0) ) );

         return;
      end if;

      Info := Map.Element (To);

      Check_Present : for I in 1 .. Info.Count loop
         if Info.Dest (I) = Dest then -- Already a destination for To
            return;
         end if;
      end loop Check_Present;

      Info.Count := Info.Count + 1;
      Info.Dest (Info.Count) := Dest;
      Map.Replace (Key => To, New_Item => Info);
   end Add;

   procedure Find_Corner (Map : in ID_Maps.Map; ID : out Light_ID; Info : out ID_Info) is
      procedure Check (Position : in ID_Maps.Cursor);
      -- If Position has Count = 2, sets Found to True and ID to the key for Position, and Info to the value for Position

      Found : Boolean := False;

      procedure Check (Position : in ID_Maps.Cursor) is
         Key   : constant Light_ID := ID_Maps.Key (Position);
         Value : constant ID_Info  := ID_Maps.Element (Position);
      begin -- Check
         if Found then
            return;
         end if;

         if Value.Count = 2 then
            Found := True;
            ID := Key;
            Info := Value;
         end if;
      end Check;
   begin -- Find_Corner
      Map.Iterate (Process => Check'Access);

      if not Found then
         raise Program_Error with "Find_Corner: no corner found";
      end if;
   end Find_Corner;

   procedure Del_Dest (Map : in out ID_Maps.Map; Dest : in Light_ID; Source : in Light_ID) is
      Info  : ID_Info := Map.Element (Source);
      Found : Boolean := False;
      Index : Positive;
   begin -- Del_Dest
      Find_Dest : for I in 1 .. Info.Count loop
         if Info.Dest (I) = Dest then
            Found := True;
            Index := I;

            exit Find_Dest;
         end if;
      end loop Find_Dest;

      if not Found then
         raise Program_Error with "Del_Dest:" & Dest'Image & " not in the destinations for" & Source'Image;
      end if;

      Info.Dest := Info.Dest (1 .. Index - 1) & Info.Dest (Index + 1 .. 4) & 0;
      Info.Count := Info.Count - 1;
      Map.Replace (Key => Source, New_Item => Info);
   end Del_Dest;

   procedure Find_Edge (Map : in ID_Maps.Map; Ring : in ID_List; ID : in out Light_ID; Info : in out ID_Info) is
      Found : Boolean;
      Next  : ID_Info;
   begin -- Find_Edge
      Search : for I in 1 .. Info.Count loop
         Found := False;

         Check_Ring : for Light of Ring loop
            if Light = Info.Dest (I) then
               Found := True;

               exit Check_Ring;
            end if;
         end loop Check_Ring;

         if not Found then
            Next := Map.Element (Info.Dest (I) );

            if Next.Count < 4 then
               ID := Info.Dest (I);
               Info := Next;

               return;
            end if;
         end if;
      end loop Search;

      -- If we get here, ID is unchanged
   end Find_Edge;

   Input       : Ada.Text_IO.File_Type;
   ID_Map      : ID_Maps.Map;
   Num_Lights  : Positive;
   Side_Length : Positive;
   Current     : Light_ID;
   Info        : ID_Info;

   use type Ada.Containers.Count_Type;
begin -- AoA_04_2
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_06");

   All_Lines : loop
      exit All_Lines when Ada.Text_IO.End_Of_File (Input);

      One_Line : declare
         Line : constant String := Ada.Text_IO.Get_Line (Input);

         Start : Positive;
         Stop  : Integer := Ada.Strings.Fixed.Index (Line, "-") - 1;
         To    : Light_ID;

         From : constant Light_ID := Light_ID'Value (Line (1 .. Stop) );
      begin -- One_Line
         --  ID_Set.Include (New_Item => From);

         All_Dests : loop
            Start := Stop + 2;

            exit All_Dests when Start not in Line'Range;

            Stop := Ada.Strings.Fixed.Index (Line, ",", Start) - 1;

            if Stop < Start then
               Stop := Line'Last;
            end if;

            To := Light_ID'Value (Line (Start .. Stop) );
            --  ID_Set.Include (New_Item=> To);
            Add (Map => ID_Map, Dest => To, To => From);
            Add (Map => ID_Map, Dest => From, To => To);
         end loop All_Dests;
      end One_Line;
   end loop All_Lines;

   Ada.Text_IO.Close (File => Input);
   Num_Lights := Integer (ID_Map.Length);
   Side_Length := PragmARC.Math.Sqrt (Num_Lights);

   Track_Ring : declare
      Ring : ID_List (1 .. 4 * Side_Length - 4);
      Last : Natural;
   begin -- Track_Ring
      Remove_Outer : loop
         exit Remove_Outer when ID_Map.Length < 2;

         Find_Corner (Map => ID_Map, ID => Current, Info => Info);
         Last := 1;
         Ring (Last) := Current;

         Whole_Ring : loop
            Current := Ring (1);
            Find_Edge (Map => ID_Map, Ring => Ring (1 .. Last), ID => Current, Info => Info);

            exit Whole_Ring when Current = Ring (1);

            Last := Last + 1;
            Ring (Last) := Current;
         end loop Whole_Ring;

         Delete : for R in 1 .. Last loop
            Info := ID_Map.Element (Ring (R) );

            Disconnect : for I in 1 .. Info.Count loop
               Del_Dest (Map => ID_Map, Dest => Ring (R), Source => Info.Dest (I) );
            end loop Disconnect;

            ID_Map.Delete (Key => Ring (R) );
         end loop Delete;
      end loop Remove_Outer;
   end Track_Ring;

   Ada.Text_IO.Put_Line (Item => ID_Map.First_Key'Image);
end AoA_06_1;
