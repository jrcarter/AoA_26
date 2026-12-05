with Ada.Text_IO;
with PragmARC.Images.Image;
with PragmARC.Splitting.Strings;

procedure AoA_05_1 is
   type Button_ID is (App, Mult, Div, Repl, Oct, Back);
   subtype Digit is Character range '0' .. '9';

   type Button_Info (Kind : Button_ID := App) is record
      case Kind is
      when App =>
         Add : Digit;
      when Mult =>
         Times : Natural;
      when Div =>
         By    : Positive;
      when Repl =>
         From  : Digit;
         To    : Digit;
      when Oct | Back =>
         null;
      end case;
   end record;

   subtype Display_String is String (1 .. 3);

   procedure Apply (Button : in Button_Info; Display : in out Display_String);
   -- Applies the operation of Button to Display

   procedure Apply (Button : in Button_Info; Display : in out Display_String) is
      use PragmARC.Images;
   begin -- Apply
      case Button.Kind is
      when App =>
         if Display = "  0" then
            Display (3) := Button.Add;
         else
            Display := Display (2 .. 3) & Button.Add;
         end if;
      when Mult =>
         Display := Image (Integer'Value (Display) * Button.Times, Width => 3);
      when Div =>
         Display := Image (Integer'Value (Display) / Button.By, Width => 3);
      when Repl =>
         Replace : for I in Display'Range loop
            if Display (I) = Button.From then
               Display (I) := Button.To;
            end if;
         end loop Replace;
      when Oct =>
         Display := Image (Integer'Value (Display), Width => 3, Base => 8);
      when Back =>
         if Display (1 .. 2) = "  " then
            Display := "  0";
         else
            Display := ' ' & Display (1 .. 2);
         end if;
      end case;
   end Apply;

   type Button_List is array (1 .. 9) of Button_Info;

   type Result_Set is array (0 .. 999) of Boolean;

   Input   : Ada.Text_IO.File_Type;
   Field   : PragmARC.Splitting.Strings.Field_List;
   Button  : Button_List;
   Display : Display_String;
   Result  : Result_Set := (0 => True, others => False);
   Save_1  : Display_String;
   save_2  : Display_String;
   Total   : Natural    := 0;
begin -- AoA_05_1
   Ada.Text_IO.Open (File => Input, Mode => Ada.Text_IO.In_File, Name => "input_05");
   Field := PragmARC.Splitting.Strings.Parsed (Ada.Text_IO.Get_Line (Input) );
   Ada.Text_IO.Close (File => Input);

   All_Buttons : for I in Button'Range loop
      One_Button : declare
         Text : constant String := Field.Element (I);
      begin -- One_Button
         case Text'Length is
         when 3 =>
            Button (I) := (Kind => App, Add => Text (Text'First + 1) );
         when 4 =>
            if Text (Text'First + 1) = '*' then
               Button (I) := (Kind => Mult, Times => Integer'Value (Text (Text'First + 2) & "") );
            else
               Button (I) := (Kind => Div, By => Integer'Value (Text (Text'First + 2) & "") );
            end if;
         when 5 =>
            Button (I) := (Kind => Oct);
         when 6 =>
            if Text (Text'First + 1 .. Text'First + 4) = "bksp" then
               Button (I) := (Kind => Back);
            else
               Button (I) := (Kind => Repl, From => Text (Text'First + 1), To => Text (Text'First + 4) );
            end if;
         when others =>
            raise Program_Error with "Invalid button " & Text;
         end case;
      end One_Button;
   end loop All_Buttons;

   First : for F in Button'Range loop
      Display := "  0";
      Apply (Button => Button (F), Display => Display);
      Result (Integer'Value (Display) ) := True;
      Save_1 := Display;

      Second : for S in Button'Range loop
         Display := Save_1;
         Apply (Button => Button (S), Display => Display);
         Result (Integer'Value (Display) ) := True;
         Save_2 := Display;

         Third : for T in Button'Range loop
            Display := Save_2;
            Apply (Button => Button (T), Display => Display);
            Result (Integer'Value (Display) ) := True;
         end loop Third;
      end loop Second;
   end loop First;

   Sum : for I in Result'Range loop
      if Result (I) then
         Total := Total + I;
      end if;
   end loop Sum;

   Ada.Text_IO.Put_Line (Item => Total'Image);
end AoA_05_1;
