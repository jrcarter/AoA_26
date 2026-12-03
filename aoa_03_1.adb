with Ada.Text_IO;

procedure AoA_03_1 is
   Map_Size : constant := 141;

   Tree : constant Character := '#';

   subtype Map_Row is String (1 .. Map_Size);
   type Map_Layout is array (1 .. Map_Size) of Map_Row;

   Input  : Ada.Text_IO.File_Type;
   Forest : Map_Layout;
   Count  : Natural := 0;
begin -- AoA_03_1
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_03");

   All_Rows : for Y in Forest'Range loop
      Forest (Y) := Ada.Text_IO.Get_Line (Input);
   end loop All_Rows;

   Ada.Text_IO.Close (File => Input);

   All_Tops : for Y in 1 .. Map_Size - 1 loop
      All_Sides : for X in 1 .. Map_Size - 1 loop
         All_Sizes : for S in 1 .. Map_Size - Integer'Max (Y, X) loop
            if Forest (Y) (X) = Tree and Forest (Y) (X + S) = Tree and Forest (Y + S) (X) = Tree and Forest (Y + S) (X + S) = Tree
            then
               Count := Count + 1;
            end if;
         end loop All_Sizes;
      end loop All_Sides;
   end loop All_Tops;

   Ada.Text_IO.Put_Line (Item => Count'Image);
end AoA_03_1;
