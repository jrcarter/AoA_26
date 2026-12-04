with Ada.Text_IO;

procedure AoA_04_2 is
   use type Ada.Text_IO.File_Mode;

   function All_Concatenated (Input : in Ada.Text_IO.File_Type) return String with
      Pre  => Ada.Text_IO.Is_Open (Input) and then Ada.Text_IO.Mode (Input) = Ada.Text_IO.In_File,
      Post => All_Concatenated'Result'First = 1;

   function Valid_Length (Barcode : in String; Length : in Positive) return Boolean with Pre => Barcode'First = 1;
   -- Returns True if a reconstructed barcode of length Length will match Barcode; False otherwise

   function All_Concatenated (Input : in Ada.Text_IO.File_Type) return String is
      (if Ada.Text_IO.End_Of_File (Input) then "" else Ada.Text_IO.Get_Line (Input) & All_Concatenated (Input) );

   function Valid_Length (Barcode : in String; Length : in Positive) return Boolean is
      Solution : String (1 .. Length) := (others => '?');
      J        : Positive;
   begin -- Valid_Length
      All_Positions : for I in Solution'Range loop
         J := I;

         All_Matches : loop
            exit All_Matches when J not in Barcode'Range;

            if Barcode (J) = '?' then -- Anything will match
               null;
            elsif Solution (I) = '?' then -- Not yet determined
               Solution (I) := Barcode (J);
            elsif Solution (I) /= Barcode (J) then -- Not a match
               return False;
            else -- Matches so far
               null;
            end if;

            J := J + Length;
         end loop All_Matches;
      end loop All_Positions;

      return True;
   end Valid_Length;

   Input : Ada.Text_IO.File_Type;
begin -- AoA_04_2
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_04");

   Get_Barcode : declare
      Barcode : constant String := All_Concatenated (Input);
   begin -- Get_Barcode
      All_Lengths : for L in Barcode'Range loop
         if Valid_Length (Barcode, L) then
            Ada.Text_IO.Put_Line (Item => L'Image);

            exit All_Lengths;
         end if;
      end loop All_Lengths;
   end Get_Barcode;

   Ada.Text_IO.Close (File => Input);
end AoA_04_2;
