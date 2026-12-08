with Ada.Containers.Indefinite_Ordered_Maps;
with Ada.Containers.Indefinite_Vectors;
with Ada.Strings.Fixed;
with Ada.Text_IO;

procedure AoA_07_1 is
   package String_Lists is new Ada.Containers.Indefinite_Vectors (Index_Type => Positive, Element_Type => String);

   type Kind_ID is (Definition, Offset, Between);

   type Coordinate is record
      X : Integer;
      Y : Integer;
   end record;

   package Coord_Maps is new Ada.Containers.Indefinite_Ordered_Maps (Key_Type => String, Element_Type => Coordinate);

   package Index_Lists is new Ada.Containers.Indefinite_Vectors (Index_Type => Positive, Element_Type => Positive);

   function Kind (Instruction : in String) return Kind_ID;
   -- Returns the kind of Instruction

   procedure Apply_Def
      (Instruction : in String; Index : in Positive; Map : in out Coord_Maps.Map; Delete : in out Index_Lists.Vector)
   with
      Pre => Ada.Strings.Fixed.Index (Instruction, " is at ") > 0 and Instruction'First = 1;
   -- Processes the definition Instruction, updating Map with the definition and Delete with Index

   procedure Apply_Off
      (Instruction : in String; Index : in Positive; Map : in out Coord_Maps.Map; Delete : in out Index_Lists.Vector)
   with
      Pre => (Ada.Strings.Fixed.Index (Instruction, " is +") > 0 or Ada.Strings.Fixed.Index (Instruction, " is -") > 0) and
             Instruction'First = 1;
   -- Processes the offset Instruction if possible, updating Map with the definition and Delete with Index if processed

   procedure Apply_Bet
      (Instruction : in String; Index : in Positive; Map : in out Coord_Maps.Map; Delete : in out Index_Lists.Vector)
   with
      Pre => Ada.Strings.Fixed.Index (Instruction, " is between ") > 0 and Instruction'First = 1;
   -- Processes the between Instruction if possible, updating Map with the definition and Delete with Index if processed

   function Kind (Instruction : in String) return Kind_ID is
      Loc : constant Positive := Ada.Strings.Fixed.Index (Instruction, " is ") + 4;
   begin -- Kind
      case Instruction (Loc) is
      when 'a' =>
         return Definition;
      when 'b' =>
         return Between;
      when others =>
         return Offset;
      end case;
   end Kind;

   procedure Apply_Def
      (Instruction : in String; Index : in Positive; Map : in out Coord_Maps.Map; Delete : in out Index_Lists.Vector)
   is
      Name  : constant Positive   := Ada.Strings.Fixed.Index (Instruction, " ") - 1;
      Start : constant Positive   := Ada.Strings.Fixed.Index (Instruction, " at ") + 4;
      Stop  : constant Positive   := Ada.Strings.Fixed.Index (Instruction, ",") - 1;
      Coord : constant Coordinate := (X => Integer'Value (Instruction (Start .. Stop) ),
                                      Y => Integer'Value (Instruction (Stop + 2 .. Instruction'Last) ) );
   begin -- Apply_Def
      Map.Insert (Key => Instruction (1 .. Name), New_Item => Coord);
      Delete.Append (New_Item => Index);
   end Apply_Def;

   procedure Apply_Off
      (Instruction : in String; Index : in Positive; Map : in out Coord_Maps.Map; Delete : in out Index_Lists.Vector)
   is
      Name  : constant Positive := Ada.Strings.Fixed.Index (Instruction, " ") - 1;
      Start : constant Positive := Ada.Strings.Fixed.Index (Instruction, " is ") + 4;
      Stop  : constant Positive := Ada.Strings.Fixed.Index (Instruction, ",") - 1;
      From  : constant Positive := Ada.Strings.Fixed.Index (Instruction, " from ") + 6;
      Dx    : constant Integer  := Integer'Value (Instruction (Start .. Stop) );
      Dy    : constant Integer  :=
                Integer'Value (Instruction (Stop + 2 .. Ada.Strings.Fixed.Index (Instruction, " ", Stop) - 1 ) );

      Coord : Coordinate;
   begin -- Apply_Off
      if not Map.Contains (Instruction (From .. Instruction'Last) ) then
         return; -- Cannot process Instruction yet
      end if;

      Coord := Map.Element (Instruction (From .. Instruction'Last) );
      Coord.X := Coord.X + Dx;
      Coord.Y := Coord.Y + Dy;
      Map.Insert (Key => Instruction (1 .. Name), New_Item => Coord);
      Delete.Append (New_Item => Index);
   end Apply_Off;

   procedure Apply_Bet
      (Instruction : in String; Index : in Positive; Map : in out Coord_Maps.Map; Delete : in out Index_Lists.Vector)
   is
      Name  : constant Positive := Ada.Strings.Fixed.Index (Instruction, " ") - 1;
      Start : constant Positive := Ada.Strings.Fixed.Index (Instruction, " between ") + 9;
      Stop  : constant Positive := Ada.Strings.Fixed.Index (Instruction, " and ") - 1;
      Secnd : constant Positive := Stop + 6;

      Left  : Coordinate;
      Right : Coordinate;
   begin -- Apply_Bet
      if not Map.Contains (Instruction (Start .. Stop) ) Or not Map.Contains (Instruction (Secnd .. Instruction'Last) ) then
         return; -- Cannot process Instruction yet
      end if;

      Left  := Map.Element (Instruction (Start .. Stop) );
      Right := Map.Element (Instruction (Secnd .. Instruction'Last) );
      Left.X := (Left.X + Right.X) / 2;
      Left.Y := (Left.Y + Right.Y) / 2;
      Map.Insert (Key => Instruction (1 .. Name), New_Item => Left);
      Delete.Append (New_Item => Index);
   end Apply_Bet;

   Target : constant String := "SHOVEL";

   Input  : Ada.Text_IO.File_Type;
   Instr  : String_Lists.Vector;
   Map    : Coord_Maps.Map;
   Delete : Index_Lists.Vector;
   Result : Coordinate;
begin -- AoA_07_1
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_07");

   Fill_Instr : loop
      exit Fill_Instr when Ada.Text_IO.End_Of_File (Input);

      Instr.Append (New_Item => Ada.Text_IO.Get_Line (Input) );
   end loop Fill_Instr;

   Ada.Text_IO.Close (File => Input);

   All_Passes : loop
      Delete.Clear;

      One_Pass : for I in 1 .. Instr.Last_Index loop
         One_Instr : declare
            Instruction : String renames Instr.Element (I);
         begin -- One_Instr
            case Kind (Instruction) is
            when Definition =>
               Apply_Def (Instruction => Instruction, Index => I, Map => Map, Delete => Delete);
            when Offset =>
               Apply_Off (Instruction => Instruction, Index => I, Map => Map, Delete => Delete);
            when Between =>
               Apply_Bet (Instruction => Instruction, Index => I, Map => Map, Delete => Delete);
            end case;
         end One_Instr;

         exit All_Passes when Map.Contains (Target);
      end loop One_Pass;

      Delete_Found : for I in reverse 1 .. Delete.Last_Index loop
         Instr.Delete (Index => Delete.Element (I) );
      end loop Delete_Found;
   end loop All_Passes;

   Result := Map.Element (Target);
   Ada.Text_IO.Put_Line (Item => Result.X'Image & Result.Y'Image);
end AoA_07_1;
