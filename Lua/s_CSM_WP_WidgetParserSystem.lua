local s_CSM_WP_WidgetParserSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WP_WidgetParserSystem:OnConstruct()
end

function s_CSM_WP_WidgetParserSystem:OnInitialize()
  local Linear = _SP.UIUtil.HexToFLinearColor("#FFF6CAFF")
  self.DefaultPanelBaseData = {ButtonFuncObject = nil, GetParamsFunc = nil}
  self.DefaultTextParam = {
    FontSize = 32,
    FontPath = "/Engine/EngineFonts/Roboto.Roboto",
    RichTextStyle = "/Game/Font/Common/Chinese_Simplified/DT_RichTextData_Chinese_Simplified.DT_RichTextData_Chinese_Simplified",
    FontColor = Linear
  }
  self.DefaultRichTextDataTable = "/Script/Engine.DataTable'/Game/StartUpDev/Font/Common/Chinese_Simplified/DT_RichTextData_Chinese_Simplified.DT_RichTextData_Chinese_Simplified'"
  self.CPPUIManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameUIManager.StaticClass())
  self.BtnNormalPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/GM/T_GM_MenuEntry_Normal.T_GM_MenuEntry_Normal"
  self.BtnHoverPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/GM/T_GM_MenuEntry_Hover.T_GM_MenuEntry_Hover"
  self.CurMainTabName = ""
  self.FontDels = {}
  if _SP.LoadManager then
    self.FontDels[#self.FontDels + 1], self.FontFamilyObj = _SP.LoadManager:SyncLoadAsset(self.DefaultTextParam.FontPath, "GMDebug")
    self.FontDels[#self.FontDels + 1], self.RichTextStyle = _SP.LoadManager:SyncLoadAsset(self.DefaultTextParam.RichTextStyle, "GMDebug")
  end
end

function s_CSM_WP_WidgetParserSystem:OnUnInitialize()
  if _SP.LoadManager and self.FontDels ~= nil then
    for i = 1, #self.FontDels do
      _SP.LoadManager:ReleaseLoadHandle(self.FontDels[i])
    end
  end
  self.FontDels = {}
  self.FontFamilyObj = nil
  self.RichTextStyle = nil
end

function s_CSM_WP_WidgetParserSystem:StringToAlignment(Str, Type)
  if "" == Str then
    Str = "Left"
  end
  if "Horizontal" == Type then
    if "Left" == Str then
      return UE.EHorizontalAlignment.HAlign_Left
    elseif "Center" == Str then
      return UE.EHorizontalAlignment.HAlign_Center
    elseif "Right" == Str then
      return UE.EHorizontalAlignment.HAlign_Right
    elseif "Fill" == Str then
      return UE.EHorizontalAlignment.HAlign_Fill
    else
      return UE.EHorizontalAlignment.HAlign_Left
    end
  else
    if "Left" ~= Str then
    end
    do return UE.EVerticalAlignment.VAlign_Top end
    goto lbl_71
    if "Center" == Str then
      return UE.EVerticalAlignment.VAlign_Center
    elseif "Bottom" == Str then
      return UE.EVerticalAlignment.VAlign_Bottom
    elseif "Fill" == Str then
      return UE.EVerticalAlignment.VAlign_Fill
    else
      return UE.EVerticalAlignment.VAlign_Top
    end
  end
  ::lbl_71::
end

function s_CSM_WP_WidgetParserSystem:ParseJson(WidgetJson, PanelBaseData)
  local json = require("Util/Json/dkjson")
  local WidgetTable, pos, err = json.decode(WidgetJson)
  if nil == WidgetTable then
    _SP.Logger.LogWarn("widget json decode failed\239\188\154 %s", err)
    return
  end
end

function s_CSM_WP_WidgetParserSystem:SetWidgetSlotFill(Widget)
  if Widget then
    local Slot = Widget.Slot
    Slot:SetHorizontalAlignment(self:StringToAlignment("Fill", "Horizontal"))
    Slot:SetVerticalAlignment(self:StringToAlignment("Fill", "Vertical"))
  end
end

function s_CSM_WP_WidgetParserSystem:GenerateContent(TabTable, PanelBaseData)
  if nil == TabTable then
    _SP.Logger.LogWarn("widget json maintab is nil")
    return
  end
  if nil == self.CPPUIManager then
    _SP.Logger.LogWarn("CPPUIManager is nil")
    return
  end
  if nil == PanelBaseData then
    PanelBaseData = self.DefaultPanelBaseData
  end
  self.PanelBaseData = PanelBaseData
  local RetBtnHandlers = {}
  local RetTextWidgetTable = {}
  self.CurMainTabName = TabTable.name
  local ContentBox = self:ParserContentBox(TabTable, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
  return RetBtnHandlers, RetTextWidgetTable, ContentBox
end

function s_CSM_WP_WidgetParserSystem:ParseContent(WidgetTable)
  local ContentBox = self.CPPUIManager:CreateUWidgetByType("scrollbox")
  self:AddChildToBox(ContentBox, WidgetTable)
  return ContentBox
end

function s_CSM_WP_WidgetParserSystem:ParserContentBox(TabTable, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
  local ContentContainWidget = {}
  local ContentBox = {}
  local TabContent = TabTable.content
  if PanelBaseData.ContentWidgetClass then
    ContentContainWidget = UE.UWidgetBlueprintLibrary.Create(_SP.GetWorld(), PanelBaseData.ContentWidgetClass)
    if ContentContainWidget then
      for i = 1, #TabContent do
        if TabContent[i].type == "bp_richtext" then
          local RichWidget = ContentContainWidget.RichText
          if RichWidget and TabContent[i].params.context ~= nil then
            RichWidget:SetText(TabContent[i].params.context)
          end
        end
      end
      return ContentContainWidget
    end
  else
    ContentBox = self.CPPUIManager:CreateUWidgetByType("scrollbox")
    local TabContentType = TabTable.contenttype or "vertical"
    if "vertical" == TabContentType then
      ContentBox:SetOrientation(UE.EOrientation.Orient_Vertical)
    else
      ContentBox:SetOrientation(UE.EOrientation.Orient_Horizontal)
    end
    ContentBox:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local Thickness = UE.FVector2D()
    Thickness.X = 30
    Thickness.Y = 10
    ContentBox:SetScrollbarThickness(Thickness)
    ContentContainWidget = ContentBox
  end
  if TabContent then
    self:AddChildToBox(ContentBox, TabContent, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
  end
  return ContentContainWidget
end

function s_CSM_WP_WidgetParserSystem:AddChildToBox(BoxWidget, AllChildWidgetTable, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
  if AllChildWidgetTable and BoxWidget and #AllChildWidgetTable > 0 then
    if (BoxWidget:IsA(UE.UScrollBox) or BoxWidget:IsA(UE.UWrapBox)) and AllChildWidgetTable[1].params and AllChildWidgetTable[1].params.inputwidget then
      AllChildWidgetTable[1].params.inputwidget = {}
    end
    for i = 1, #AllChildWidgetTable do
      local ChildWidgetTable = AllChildWidgetTable[i]
      local ChildWidget = self:ParserContentWidget(ChildWidgetTable, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
      if (BoxWidget:IsA(UE.UScrollBox) or BoxWidget:IsA(UE.UWrapBox)) and (ChildWidgetTable.type == "input" or ChildWidgetTable.type == "gmcombobox") then
        AllChildWidgetTable[1].params.inputwidget[#AllChildWidgetTable[1].params.inputwidget + 1] = ChildWidget
      end
      local Slot = UE.USPUIFunctionLibrary.SPAddChild(BoxWidget, ChildWidget)
      if Slot then
        Slot:SetHorizontalAlignment(self:StringToAlignment(ChildWidgetTable.alignment_h or "", "Horizontal"))
        Slot:SetVerticalAlignment(self:StringToAlignment(ChildWidgetTable.alignment_v or "", "Vertical"))
        if Slot:IsA(UE.UHorizontalBoxSlot) and ChildWidgetTable.slotsize == "Fill" then
          Slot:SetSize(UE.FSlateChildSize(UE.ESlateSizeRule.Fill))
        end
        local Padding = UE.FMargin()
        Padding.Left = ChildWidgetTable.padding_left or 0
        Padding.Right = ChildWidgetTable.padding_right or 0
        Padding.Top = ChildWidgetTable.padding_top or 0
        Padding.Bottom = ChildWidgetTable.padding_bottom or 0
        Slot:SetPadding(Padding)
      end
    end
  end
end

function s_CSM_WP_WidgetParserSystem:AddWidgetToBox(BoxWidget, Widget, BoxWidgetParamsTable)
  if BoxWidget and Widget then
    local Slot = UE.USPUIFunctionLibrary.SPAddChild(BoxWidget, Widget)
    if Slot then
      Slot:SetHorizontalAlignment(self:StringToAlignment(BoxWidgetParamsTable.alignment_h or "", "Horizontal"))
      Slot:SetVerticalAlignment(self:StringToAlignment(BoxWidgetParamsTable.alignment_v or "", "Vertical"))
      local Padding = UE.FMargin()
      Padding.Left = BoxWidgetParamsTable.padding_left or 0
      Padding.Right = BoxWidgetParamsTable.padding_right or 0
      Padding.Top = BoxWidgetParamsTable.padding_top or 0
      Padding.Bottom = BoxWidgetParamsTable.padding_bottom or 0
      Slot:SetPadding(Padding)
    end
  end
end

function s_CSM_WP_WidgetParserSystem:ParserContentWidget(ContentTable, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
  local Type = ContentTable.type
  local Params = ContentTable.params
  if nil == Type or "" == Type or nil == Params then
    _SP.Logger.LogWarn("content widget type or Params is nil")
    return
  end
  if nil == self.CPPUIManager then
    _SP.Logger.LogWarn("CPPUIManager is nil")
    return
  end
  local RetWidegt = self.CPPUIManager:CreateUWidgetByType(Type)
  ContentTable.widget = RetWidegt
  if "richtext" == Type then
    RetWidegt.bOverrideDefaultStyle = true
    if self.FontFamilyObj then
      RetWidegt.DefaultTextStyleOverride.Font.FontObject = self.FontFamilyObj
    end
    RetWidegt.DefaultTextStyleOverride.Font.TypefaceFontName = "Bold"
    RetWidegt.DefaultTextStyleOverride.Font.Size = Params.fontsize or self.DefaultTextParam.FontSize
    if self.RichTextStyle then
      RetWidegt.TextStyleSet = Params.TextStyleTable or self.RichTextStyle
    end
    local Linear = _SP.UIUtil.HexToFLinearColor("FFFFFFFF")
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = Linear
    RetWidegt.DefaultTextStyleOverride.ColorAndOpacity = SlateColor
    if nil ~= Params.wraptext then
      RetWidegt:SetAutoWrapText(Params.wraptext)
    end
    if nil ~= Params.context then
      RetWidegt:SetText(Params.context)
    end
    if Params.title then
      RetTextWidgetTable[#RetTextWidgetTable + 1] = {
        ModuleName = self.CurMainTabName,
        Title = Params.title,
        Widget = RetWidegt
      }
    end
    if Params.visibility == "collapsed" then
      RetWidegt:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif "image" == Type then
    if nil ~= Params.imagepath then
      local Texture = UE.LoadObject(Params.imagepath)
      local Brush = UE.FSlateBrush()
      Brush.ResourceObject = Texture
      Brush.ImageSize.X = Texture:Blueprint_GetSizeX()
      Brush.ImageSize.Y = Texture:Blueprint_GetSizeY()
      RetWidegt:SetBrush(Brush)
    end
  elseif "text" == Type then
    if nil ~= Params.wraptext then
      RetWidegt:SetAutoWrapText(Params.wraptext)
    end
    if nil ~= Params.context then
      RetWidegt:SetText(Params.context)
      RetWidegt.Font.Size = Params.fontsize or self.DefaultTextParam.FontSize
      local SlateColor = UE.FSlateColor()
      SlateColor.SpecifiedColor = self.DefaultTextParam.FontColor
    end
    if Params.title then
      RetTextWidgetTable[#RetTextWidgetTable + 1] = {
        ModuleName = self.CurMainTabName,
        Title = Params.title,
        Widget = RetWidegt
      }
    end
    if Params.visibility == "collapsed" then
      RetWidegt:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif "button" == Type then
    if Params.clickobject and Params.clickcallback then
      if Params.inputwidget then
        local luaobject = Params.clickobject
        if type(luaobject) ~= "table" then
          luaobject = {
            Params.clickobject
          }
        end
        RetBtnHandlers[#RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(RetWidegt.OnClicked, luaobject, function(...)
          local inputwidgetparams = {}
          for i = 1, #Params.inputwidget do
            if Params.inputwidget[i].ComboBox then
              local results = {}
              string.gsub(Params.inputwidget[i].ComboBox:GetSelectedOption(), "[^" .. "|" .. "]+", function(w)
                table.insert(results, w)
              end)
              inputwidgetparams[#inputwidgetparams + 1] = results[1]
            elseif Params.inputwidget[i].EditableText_Para then
              inputwidgetparams[#inputwidgetparams + 1] = Params.inputwidget[i].EditableText_Para:GetText()
            end
          end
          if Params.extraparams then
            for i = 1, #Params.extraparams do
              inputwidgetparams[#inputwidgetparams + 1] = Params.extraparams[i]
            end
          end
          Params.clickcallback(Params.clickobject, table.unpack(inputwidgetparams))
        end)
      elseif nil == Params.buttonparamsnum or 0 == Params.buttonparamsnum then
        RetBtnHandlers[#RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(RetWidegt.OnClicked, Params.clickobject, Params.clickcallback)
      else
        RetBtnHandlers[#RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(RetWidegt.OnClicked, Params.clickobject, function(...)
          if PanelBaseData.ButtonFuncObject and PanelBaseData.GetParamsFunc then
            local ButtonFuncParams = PanelBaseData.GetParamsFunc(Params.buttonparamsnum)
            xpcall(Params.clickcallback, _SP.Logger.LogError, Params.clickobject, table.unpack(ButtonFuncParams))
          end
        end)
      end
    end
    if Params.childs then
      self:AddChildToBox(RetWidegt, Params.childs, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
    end
  elseif "horizontalbox" == Type then
    if Params.childs then
      self:AddChildToBox(RetWidegt, Params.childs, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
    end
  elseif "combobox" == Type then
    if Params.elements then
      for i = 1, #Params.elements do
        RetWidegt:AddOption(Params.elements[i])
      end
      RetWidegt:AddOption("options")
      if #Params.elements >= 1 then
        RetWidegt:SetSelectedOption(Params.elements[1])
      else
        RetWidegt:SetSelectedOption("options")
      end
      RetWidegt.Font.Size = Params.fontsize or self.DefaultTextParam.FontSize
      local SlateColor = UE.FSlateColor()
      SlateColor.SpecifiedColor = UE.FLinearColor(1, 1, 1, 1)
      RetWidegt.ItemStyle.TextColor = SlateColor
      if Params.value then
        if type(Params.value) == "number" then
          RetWidegt:SetSelectedIndex(Params.value)
        else
          RetWidegt:SetSelectedOption(Params.value)
        end
      end
      if Params.clickobject and Params.clickcallback then
        RetBtnHandlers[#RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(RetWidegt.OnSelectionChanged, Params.clickobject, function(...)
          local SelectedOption = RetWidegt:GetSelectedOption()
          local SelectedIndex = RetWidegt:GetSelectedIndex() + 1
          if "" ~= SelectedOption then
            Params.clickcallback(Params.clickobject, SelectedOption, SelectedIndex)
          end
        end)
      end
    end
  elseif "graph" == Type then
    if Params.maxdatanum then
      RetWidegt:SetMaxPointNum(Params.maxdatanum)
    end
    if Params.axisx and Params.axisy then
      local Axis = UE.FAxisValue()
      Axis.AxisXBegin = Params.axisx[1]
      Axis.AxisXEnd = Params.axisx[2]
      Axis.AxisYBegin = Params.axisy[1]
      Axis.AxisYEnd = Params.axisy[2]
      RetWidegt.AddPoints:Clear()
      local StartIndex = #Params.data > Params.maxdatanum and #Params.data - Params.maxdatanum + 1 or 1
      for i = StartIndex, #Params.data do
        local Point = UE.FVector2f()
        Point.X = Params.data[i][1]
        Point.Y = Params.data[i][2]
        RetWidegt.AddPoints:Add(Point)
      end
      RetWidegt:InitPaintWidget(Axis)
      if Params.title then
        RetTextWidgetTable[#RetTextWidgetTable + 1] = {
          ModuleName = self.CurMainTabName,
          Title = Params.title,
          Widget = RetWidegt
        }
      end
    end
  elseif "scrollbox" == Type then
    if Params.orientation == "vertical" then
      RetWidegt:SetOrientation(UE.EOrientation.Orient_Vertical)
    else
      RetWidegt:SetOrientation(UE.EOrientation.Orient_Horizontal)
    end
    if Params.thickness then
      local Thickness = UE.FVector2D()
      Thickness.X = Params.thickness[1]
      Thickness.Y = Params.thickness[2]
      RetWidegt:SetScrollbarThickness(Thickness)
    end
    if Params.childs then
      self:AddChildToBox(RetWidegt, Params.childs, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
    end
    if Params.contents then
      local Widgets = Params.contents()
      for i = 1, #Widgets do
        self:AddWidgetToBox(RetWidegt, Widgets[i], Params)
      end
    end
  elseif "input" == Type then
    local EditWidget = RetWidegt.EditableText_Para
    if Params.hinttext then
      EditWidget:SetHintText(Params.hinttext)
    end
    if Params.value then
      EditWidget:SetText(Params.value)
    end
    local SizeBoxWidget = RetWidegt.SizeBox
    if SizeBoxWidget then
      SizeBoxWidget:SetHeightOverride(60)
    end
    if Params.width and SizeBoxWidget then
      SizeBoxWidget:SetWidthOverride(Params.width)
    end
    local FontStyle = EditWidget:GetFont()
    FontStyle.Size = Params.fontsize or self.DefaultTextParam.FontSize
    EditWidget:SetFont(FontStyle)
    if Params.onvaluechanged then
      RetBtnHandlers[#RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EditWidget.OnTextChanged, self, function(...)
        Params.onvaluechanged(EditWidget:GetText())
      end)
    end
  elseif "sizebox" == Type then
  elseif "wrapbox" == Type then
    local InnerSlotPadding = UE.FVector2D()
    InnerSlotPadding.X = Params.innerx
    InnerSlotPadding.Y = Params.innery
    RetWidegt:SetInnerSlotPadding(InnerSlotPadding)
    if Params.contents then
      local Widgets = Params.contents()
      for i = 1, #Widgets do
        self:AddWidgetToBox(RetWidegt, Widgets[i], Params)
      end
    end
    if Params.childs then
      self:AddChildToBox(RetWidegt, Params.childs, RetBtnHandlers, PanelBaseData, RetTextWidgetTable)
    end
  elseif "map" == Type then
    if Params.minpos and Params.maxpos then
      RetWidegt:SetMinAndMaxPos(Params.minpos, Params.maxpos)
    end
    if Params.onmousedown then
      RetWidegt:SetIsClickAddPoint(true)
      RetBtnHandlers[#RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(RetWidegt.OnMapWidgetMouseDown, Params.callobject, function(...)
        local PointInfo = RetWidegt:GetMouseDownPoint()
        Params.onmousedown(PointInfo.ID, PointInfo.WorldPosition, PointInfo.PointColor)
      end)
    end
    if Params.color then
      RetWidegt:SetDefaultColor(Params.color)
    end
    if Params.mapsize then
      RetWidegt:SetMapSize(Params.mapsize)
    end
    for i = 1, #Params.points do
      local Info = Params.points[i]
      RetWidegt:AddInitPoints(Info.id, Info.pos, Info.color)
    end
  elseif "checkbox" == Type then
    if Params.clickobject and Params.clickcallback then
      RetBtnHandlers[#RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(RetWidegt.CheckBox_RecentEntry.OnCheckStateChanged, Params.clickobject, function(...)
        local IsCheckedState = RetWidegt.CheckBox_RecentEntry:IsChecked()
        Params.clickcallback(Params.clickobject, IsCheckedState)
      end)
    end
    if Params.context then
      RetWidegt.TextBlock_RecentCommand:SetText(Params.context)
    end
    if Params.value then
      RetWidegt.CheckBox_RecentEntry:SetIsChecked(Params.value)
    end
    RetWidegt.TextBlock_RecentCommand.Font.Size = Params.fontsize or self.DefaultTextParam.FontSize
    RetWidegt.Button_RecentCommand.Slot:SetSize(UE.FVector2D(400, 100))
  elseif "gmcombobox" == Type then
    local EditWidget = RetWidegt.EditableText_Para
    local ComboboxWidget = RetWidegt.ComboBox
    if Params.searchbox then
      RetWidegt.SearchBox:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      local FontStyle = EditWidget:GetFont()
      FontStyle.Size = Params.fontsize or self.DefaultTextParam.FontSize
      EditWidget:SetFont(FontStyle)
      RetBtnHandlers[#RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(EditWidget.OnTextChanged, self, function(...)
        ComboboxWidget:ClearOptions()
        if EditWidget:GetText() == "" then
          for i = 1, #Params.elements do
            ComboboxWidget:AddOption(Params.elements[i])
          end
          ComboboxWidget:AddOption("options")
          ComboboxWidget:SetSelectedOption("options")
        else
          ComboboxWidget:ClearOptions()
          for i = 1, #Params.elements do
            if string.find(Params.elements[i], EditWidget:GetText()) then
              ComboboxWidget:AddOption(Params.elements[i])
            end
          end
          ComboboxWidget:AddOption("options")
          ComboboxWidget:SetSelectedIndex(0)
        end
      end)
    end
    if Params.elements then
      for i = 1, #Params.elements do
        ComboboxWidget:AddOption(Params.elements[i])
      end
      ComboboxWidget:AddOption("options")
      if #Params.elements >= 1 then
        ComboboxWidget:SetSelectedOption(Params.elements[1])
      else
        ComboboxWidget:SetSelectedOption("options")
      end
      ComboboxWidget.Font.Size = Params.fontsize or self.DefaultTextParam.FontSize
      local SlateColor = UE.FSlateColor()
      SlateColor.SpecifiedColor = UE.FLinearColor(1, 1, 1, 1)
      ComboboxWidget.ItemStyle.TextColor = SlateColor
      if Params.value then
        if type(Params.value) == "number" then
          ComboboxWidget:SetSelectedIndex(Params.value)
        else
          ComboboxWidget:SetSelectedOption(Params.value)
        end
      end
      if Params.clickobject and Params.clickcallback then
        RetBtnHandlers[#RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ComboboxWidget.OnSelectionChanged, Params.clickobject, function(...)
          local SelectedOption = ComboboxWidget:GetSelectedOption()
          local SelectedIndex = ComboboxWidget:GetSelectedIndex() + 1
          if "" ~= SelectedOption then
            Params.clickcallback(Params.clickobject, SelectedOption, SelectedIndex)
          end
        end)
      end
    end
  end
  return RetWidegt, RetTextWidgetTable
end

return s_CSM_WP_WidgetParserSystem
