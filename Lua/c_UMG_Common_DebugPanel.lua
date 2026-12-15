local c_UMG_Common_DebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DebugMinimalWindow = require("Module/CommonSubModule/SubModule_GM/Controller/DebugMinimalWindow")
local DebugActionStatus = require("Module/CommonSubModule/SubModule_GM/Controller/DebugActionStatus")
c_UMG_Common_DebugPanel.BindIDTable = {}
c_UMG_Common_DebugPanel.RetTextWidgetTable = {}
c_UMG_Common_DebugPanel.WidgetTable = {
  maintab = {}
}
c_UMG_Common_DebugPanel.DefaultTopPadding = 20
c_UMG_Common_DebugPanel.InnerTopPadding = 20
c_UMG_Common_DebugPanel.InnerLeftPadding = 20

local function SetViewportMouseCapture(self, capture, force)
  local desired = true == capture
  if not force and self and self.ViewportMouseCaptureState == desired then
    return true
  end
  local getter = self and self.GetOtherSubModule
  if type(getter) ~= "function" then
    return false
  end
  local resolved, input = pcall(getter, self, "InputSystem")
  if not resolved or nil == input or "function" ~= type(input.SetViewportCaptureMouseMode) then
    return false
  end
  local ok, result = pcall(input.SetViewportCaptureMouseMode, input, desired)
  if ok and false ~= result then
    if desired and "function" == type(input.SetForbidPlayerLookInput) then
      pcall(input.SetForbidPlayerLookInput, input, false)
    end
    self.ViewportMouseCaptureState = desired
    return true
  end
  return false
end

local function ClearCachedWidgetReferences(value, visited)
  if type(value) ~= "table" then
    return
  end
  visited = visited or {}
  if visited[value] then
    return
  end
  visited[value] = true
  for key, child in pairs(value) do
    if "widget" == key then
      value[key] = nil
    elseif "clickobject" ~= key and "clickcallback" ~= key and "callobject" ~= key and "callback" ~= key and "onvaluechanged" ~= key and type(child) == "table" then
      ClearCachedWidgetReferences(child, visited)
    end
  end
end

local function ReleaseDelegateHandle(handle)
  local ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, handle)
  return ok and false ~= result
end

local function ReleaseDelegateTable(handles)
  local released = true
  for key, handle in pairs(handles or {}) do
    if ReleaseDelegateHandle(handle) then
      handles[key] = nil
    else
      released = false
    end
  end
  return released
end

function c_UMG_Common_DebugPanel:ReleaseDynamicContent()
  local released = true
  local remaining = {}
  for i = 1, #(self.BindIDTable or {}) do
    local handle = self.BindIDTable[i]
    if not ReleaseDelegateHandle(handle) then
      released = false
      remaining[#remaining + 1] = handle
    end
  end
  self.BindIDTable = remaining
  local panel = self.WidgetBP and self.WidgetBP.ContentPanel
  if panel and type(panel.GetChildrenCount) == "function" then
    for index = panel:GetChildrenCount() - 1, 0, -1 do
      local child = panel:GetChildAt(index)
      if child then
        local ok = pcall(function()
          child:SetVisibility(UE.ESlateVisibility.Collapsed)
          child:RemoveFromParent()
        end)
        if not ok then
          released = false
        end
      end
    end
    if released then
      local ok = pcall(panel.ClearChildren, panel)
      if not ok then
        released = false
      end
    end
  end
  if released then
    self.CurrentContentBox = nil
    if self.WidgetTable then
      ClearCachedWidgetReferences(self.WidgetTable)
    end
    self.RetTextWidgetTable = {}
    local metaTable = getmetatable(self)
    if metaTable then
      metaTable.Super.RetTextWidgetTable = {}
    end
  end
  return released
end

local FavoritesJson = "GM/Favorites.json"
local FavoritesCategory = "DebugMainTab"

local function ResolveMainTabIndex(self, widget)
  local index = -1
  local list = self.WidgetBP and self.WidgetBP.FallView_MainTab
  if list and type(list.GetWidgetIndex) == "function" then
    local ok, value = pcall(list.GetWidgetIndex, list, widget)
    if ok and type(value) == "number" then
      index = value
    end
  end
  if index < 0 and self.MainTabWidgetIndices then
    local cached = self.MainTabWidgetIndices[widget]
    if type(cached) == "table" then
      index = cached.Index or -1
      if index < 0 and cached.MenuId and self.MainTabDisplayOrder then
        for displayIndex, menuId in ipairs(self.MainTabDisplayOrder) do
          if menuId == cached.MenuId then
            index = displayIndex - 1
            break
          end
        end
      end
    elseif type(cached) == "number" then
      index = cached
    end
  end
  return index
end

local function ResolveMainTabMenuId(self, widget, index)
  local menuId = self.MainTabDisplayOrder and self.MainTabDisplayOrder[index + 1]
  if menuId then
    return menuId
  end
  local cached = self.MainTabWidgetIndices and self.MainTabWidgetIndices[widget]
  return type(cached) == "table" and cached.MenuId or nil
end

function c_UMG_Common_DebugPanel:IsContainsMainTab(ModuleName)
  for i = 1, #self.WidgetTable.maintab do
    if self.WidgetTable.maintab[i].name == ModuleName then
      return true
    end
  end
  return false
end

function c_UMG_Common_DebugPanel:GetButtonParams(ParamsNum)
  local ButtonParams = {}
  for i = 1, ParamsNum do
    local EditableTextName = "EditableText_Para" .. i
    ButtonParams[#ButtonParams + 1] = self.WidgetBP[EditableTextName]:GetText()
  end
  return ButtonParams
end

function c_UMG_Common_DebugPanel:GetOrAddMainTabTable(ModuleName)
  for i = 1, #self.WidgetTable.maintab do
    if self.WidgetTable.maintab[i].name == ModuleName then
      return self.WidgetTable.maintab[i]
    end
  end
  local MainTabTable = {
    name = ModuleName,
    content = {}
  }
  self.WidgetTable.maintab[#self.WidgetTable.maintab + 1] = MainTabTable
  return MainTabTable
end

function c_UMG_Common_DebugPanel:GetCurTitleTable(MainTabTable, Title)
  if MainTabTable.content then
    for i = 1, #MainTabTable.content do
      local ContentTable = MainTabTable.content[i]
      if ContentTable.title == Title then
        return ContentTable
      end
    end
  end
end

local function RefreshDynamicTextLayout(entry)
  local widget = entry.Widget
  widget:ForceLayoutPrepass()
  local height = widget:GetDesiredSize().Y
  if entry.LayoutHeight == height then
    return
  end
  entry.LayoutHeight = height
  local contentBox, node = nil, widget:GetParent()
  while nil ~= node do
    if node:IsA(UE.UScrollBox) then
      contentBox = node
    end
    node = node:GetParent()
  end
  if contentBox then
    contentBox:ForceLayoutPrepass()
  end
end

function c_UMG_Common_DebugPanel:AddOrEditText(TextTable)
  if #TextTable < 3 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_TEXT param is not correct")
    return
  end
  local TextStr = ""
  local Data = TextTable[3]
  local DataType = type(Data)
  if "number" == DataType or "boolean" == DataType or "nil" == DataType then
    TextStr = tostring(Data)
  elseif "table" == DataType then
    if getmetatable(Data) and getmetatable(Data).__tostring then
      TextStr = tostring(Data)
    else
      for key, dataValue in pairs(Data) do
        TextStr = TextStr .. tostring(dataValue) .. "\t"
      end
    end
  elseif "string" == DataType then
    TextStr = Data
  end
  if self.RetTextWidgetTable then
    for i = 1, #self.RetTextWidgetTable do
      if self.RetTextWidgetTable[i].ModuleName == TextTable[1] and self.RetTextWidgetTable[i].Title == TextTable[2] and self.bIsShow and self.RetTextWidgetTable[i].Widget and self.RetTextWidgetTable[i].Widget:IsValid() then
        local entry = self.RetTextWidgetTable[i]
        if entry.LastText ~= TextStr then
          entry.LastText = TextStr
          entry.Widget:SetText(TextStr)
          RefreshDynamicTextLayout(entry)
        end
      end
    end
  end
  local MainTabTable = self:GetOrAddMainTabTable(TextTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, TextTable[2])
    if CurTitleTable then
      CurTitleTable.params.childs[2].params.context = TextStr
    else
      local WidgetTable = {
        type = "horizontalbox",
        title = TextTable[2],
        padding_top = self.DefaultTopPadding,
        alignment_h = "Fill",
        params = {
          childs = {
            {
              type = "text",
              params = {
                context = TextTable[2]
              }
            },
            {
              type = "richtext",
              alignment_h = "Fill",
              slotsize = "Fill",
              padding_left = self.InnerLeftPadding,
              params = {
                title = TextTable[2],
                context = TextStr,
                wraptext = true
              }
            }
          }
        }
      }
      MainTabTable.content[#MainTabTable.content + 1] = WidgetTable
    end
  end
end

function c_UMG_Common_DebugPanel:AddButton(ButtonTable)
  if nil == ButtonTable or #ButtonTable < 4 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_Button param is not correct")
    return
  end
  local ButtonParamsNum = 0
  if #ButtonTable >= 5 then
    ButtonParamsNum = ButtonTable[5]
  end
  local MainTabTable = self:GetOrAddMainTabTable(ButtonTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, ButtonTable[2])
    if CurTitleTable then
      return
    else
      local WidgetTable = {
        type = "button",
        title = ButtonTable[2],
        padding_top = self.DefaultTopPadding,
        params = {
          clickobject = ButtonTable[3],
          clickcallback = ButtonTable[4],
          buttonparamsnum = ButtonParamsNum,
          childs = {
            {
              type = "text",
              params = {
                context = ButtonTable[2]
              }
            }
          }
        }
      }
      MainTabTable.content[#MainTabTable.content + 1] = WidgetTable
    end
  end
end

function c_UMG_Common_DebugPanel:AddOrEditComboBox(BoxTable)
  if nil == BoxTable or #BoxTable < 5 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_ComboBox param is not correct")
    return
  end
  local value
  if #BoxTable >= 6 then
    value = BoxTable[6]
    if type(value) == "number" then
      value = BoxTable[3][value]
    end
  end
  local MainTabTable = self:GetOrAddMainTabTable(BoxTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, BoxTable[2])
    if CurTitleTable then
      CurTitleTable.params.childs[2].params.elements = BoxTable[3]
      if value then
        CurTitleTable.params.childs[2].params.value = value
      end
      local ComboboxWidget = CurTitleTable.params.childs[2].widget
      if ComboboxWidget and ComboboxWidget:IsValid() then
        local SelectedOption = ComboboxWidget:GetSelectedOption()
        ComboboxWidget:ClearOptions()
        local NewSelectedOption = "options"
        for i = 1, #BoxTable[3] do
          ComboboxWidget:AddOption(BoxTable[3][i])
          if SelectedOption == BoxTable[3][i] then
            NewSelectedOption = SelectedOption
          end
        end
        ComboboxWidget:AddOption("options")
        if value then
          NewSelectedOption = value
        end
        ComboboxWidget:SetSelectedOption(NewSelectedOption)
      end
      return
    else
      local child = {
        type = "combobox",
        padding_left = self.InnerLeftPadding,
        params = {
          elements = BoxTable[3],
          clickobject = BoxTable[4],
          clickcallback = BoxTable[5],
          value = BoxTable[6]
        }
      }
      local object = BoxTable[4]
      local callback = BoxTable[5]
      child.params.clickobject = self
      
      function child.params.clickcallback(clickobject, SelectedValue, SelectedIndex)
        child.params.value = SelectedValue
        if object and callback then
          callback(object, SelectedValue, SelectedIndex)
        end
      end
      
      local WidgetTable = {
        type = "horizontalbox",
        savetype = "combobox",
        title = BoxTable[2],
        padding_top = self.DefaultTopPadding,
        params = {
          childs = {
            {
              type = "text",
              params = {
                context = BoxTable[2]
              }
            },
            child
          }
        }
      }
      MainTabTable.content[#MainTabTable.content + 1] = WidgetTable
    end
  end
end

function c_UMG_Common_DebugPanel:SetComboBoxValue(BoxTable)
  if nil == BoxTable or #BoxTable < 3 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_ComboBox param is not correct")
    return
  end
  local MainTabTable = self:GetOrAddMainTabTable(BoxTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, BoxTable[2])
    if CurTitleTable then
      local ComboboxWidget = CurTitleTable.params.childs[2].widget
      if ComboboxWidget and ComboboxWidget:IsValid() then
        if type(BoxTable[3]) == "number" then
          ComboboxWidget:SetSelectedIndex(BoxTable[3])
        else
          ComboboxWidget:SetSelectedOption(BoxTable[3])
        end
      end
      return
    else
      _SP.Logger.LogWarn("combobox name or module is not correct")
    end
  end
end

function c_UMG_Common_DebugPanel:AddInputButton(BoxTable)
  if nil == BoxTable or #BoxTable < 5 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_AddInputButton param is not correct")
    return
  end
  local MainTabTable = self:GetOrAddMainTabTable(BoxTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, BoxTable[2])
    if CurTitleTable then
      return
    else
      local WidgetTable = {
        type = "scrollbox",
        savetype = "inputbutton",
        title = BoxTable[2],
        padding_top = self.DefaultTopPadding,
        params = {
          orientation = "horizontal",
          innerx = self.InnerLeftPadding,
          innery = self.InnerTopPadding,
          childs = {}
        }
      }
      local extraparams
      if #BoxTable >= 6 then
        extraparams = BoxTable[6]
      end
      WidgetTable.params.childs[#WidgetTable.params.childs + 1] = {
        type = "button",
        padding_left = 0,
        params = {
          inputwidget = {},
          clickobject = BoxTable[3],
          clickcallback = BoxTable[4],
          extraparams = extraparams,
          childs = {
            {
              type = "text",
              params = {
                context = BoxTable[2]
              }
            }
          }
        }
      }
      for i = 1, #BoxTable[5] do
        if BoxTable[5][i].type == "input" then
          local HintText = ""
          if BoxTable[5][i].hinttext then
            HintText = BoxTable[5][i].hinttext
          end
          local value = BoxTable[5][i].value
          local width = BoxTable[5][i].width or 200
          local child = {
            type = "input",
            padding_left = self.InnerLeftPadding,
            params = {
              hinttext = HintText,
              value = value,
              width = width
            }
          }
          
          function child.params.onvaluechanged(changedvalue)
            child.params.value = changedvalue
          end
          
          WidgetTable.params.childs[#WidgetTable.params.childs + 1] = child
        elseif BoxTable[5][i].type == "combobox" then
          local elements = {}
          if BoxTable[5][i].elements then
            elements = BoxTable[5][i].elements
          end
          local object = BoxTable[5][i].object
          local callback = BoxTable[5][i].callback
          local value = BoxTable[5][i].value
          local child = {
            type = "gmcombobox",
            padding_left = self.InnerLeftPadding,
            params = {
              elements = elements,
              clickobject = object,
              clickcallback = callback,
              value = value,
              searchbox = BoxTable[5][i].searchbox
            }
          }
          child.params.clickobject = self
          
          function child.params.clickcallback(clickobject, SelectedValue, SelectedIndex)
            child.params.value = SelectedValue
            if object and callback then
              callback(object, SelectedValue, SelectedIndex)
            end
          end
          
          WidgetTable.params.childs[#WidgetTable.params.childs + 1] = child
        end
      end
      MainTabTable.content[#MainTabTable.content + 1] = WidgetTable
    end
  end
end

function c_UMG_Common_DebugPanel:EditInputButton(BoxTable)
  if nil == BoxTable or #BoxTable < 3 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_EditInputButton param is not correct")
    return
  end
  local MainTabTable = self:GetOrAddMainTabTable(BoxTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, BoxTable[2])
    if CurTitleTable then
      for i = 1, #BoxTable[3] do
        local index = BoxTable[3][i].index + 1
        local elements = BoxTable[3][i].elements
        local value = BoxTable[3][i].value
        local ChildWidget = CurTitleTable.params.childs[index].widget
        if ChildWidget and ChildWidget:IsValid() then
          local ComboboxWidget = ChildWidget.ComboBox
          if ComboboxWidget then
            local CurSelected = ComboboxWidget:GetSelectedOption()
            if elements then
              CurTitleTable.params.childs[index].params.elements = elements
              ComboboxWidget:ClearOptions()
              for j = 1, #elements do
                ComboboxWidget:AddOption(elements[j])
              end
              ComboboxWidget:AddOption("options")
            end
            if value then
              if type(value) == "number" then
                ComboboxWidget:SetSelectedIndex(value - 1)
              else
                ComboboxWidget:SetSelectedOption(value)
              end
            else
              local found = false
              for _, v in ipairs(CurTitleTable.params.childs[index].params.elements) do
                if v == CurSelected then
                  found = true
                  break
                end
              end
              if false == found then
                ComboboxWidget:SetSelectedOption("options")
              else
                ComboboxWidget:SetSelectedOption(CurSelected)
              end
            end
          else
            local EditWidget = ChildWidget.EditableText_Para
            if value then
              CurTitleTable.params.childs[index].params.value = value
              EditWidget:SetText(value)
            end
          end
        end
      end
    end
  end
end

function c_UMG_Common_DebugPanel:AddOrEditBox(BoxTable)
  if nil == BoxTable or #BoxTable < 3 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_ComboBox param is not correct")
    return
  end
  
  local function WidgetsFunc(...)
    local MainTabTable = self:GetOrAddMainTabTable(BoxTable[1])
    local Widgets = {}
    if MainTabTable and BoxTable[3].content then
      for i, v in ipairs(BoxTable[3].content) do
        local CurTitleTable = self:GetCurTitleTable(MainTabTable, v)
        if CurTitleTable then
          Widgets[#Widgets + 1] = CurTitleTable.widget
        end
      end
    end
    return Widgets
  end
  
  local MainTabTable = self:GetOrAddMainTabTable(BoxTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, BoxTable[2])
    if CurTitleTable then
      return
    else
      local type = BoxTable[3].type
      local WidgetTable = {}
      local ContentParamTable = {}
      local alignment_h = "Left"
      if "wrapbox" == type then
        alignment_h = "Fill"
      end
      WidgetTable = {
        type = type,
        title = BoxTable[2],
        padding_top = self.DefaultTopPadding,
        alignment_h = alignment_h,
        params = {
          orientation = BoxTable[3].orientation or "horizontal",
          thickness = {"30", "30"},
          contents = WidgetsFunc,
          innerx = self.InnerLeftPadding,
          innery = self.InnerTopPadding
        }
      }
      ContentParamTable = WidgetTable.params
      if "scrollbox" == type then
        if ContentParamTable.orientation == "vertical" then
          ContentParamTable.padding_top = self.InnerTopPadding
        else
          ContentParamTable.padding_left = self.InnerLeftPadding
        end
      else
        ContentParamTable.padding_top = self.InnerTopPadding
        ContentParamTable.padding_left = self.InnerLeftPadding
      end
      MainTabTable.content[#MainTabTable.content + 1] = WidgetTable
    end
  end
end

function c_UMG_Common_DebugPanel:AddGraph(GraphTable)
  if nil == GraphTable or #GraphTable < 4 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_Graph param is not correct")
    return
  end
  local InitData = {}
  if #GraphTable >= 5 then
    InitData = GraphTable[5]
  end
  local MaxDataNum = 1000
  if #GraphTable >= 6 then
    MaxDataNum = GraphTable[6]
  end
  local MainTabTable = self:GetOrAddMainTabTable(GraphTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, GraphTable[2])
    if CurTitleTable then
      return
    else
      local WidgetTable = {
        type = "scrollbox",
        title = GraphTable[2],
        params = {
          orientation = "horizontal",
          thickness = {"30", "30"},
          childs = {
            {
              type = "text",
              params = {
                context = GraphTable[2],
                visibility = "collapsed"
              }
            },
            {
              type = "graph",
              padding_left = 100,
              padding_right = 30,
              padding_top = 30,
              padding_bottom = 30,
              params = {
                axisx = GraphTable[3],
                axisy = GraphTable[4],
                data = InitData,
                title = GraphTable[2],
                maxdatanum = MaxDataNum
              }
            }
          }
        }
      }
      MainTabTable.content[#MainTabTable.content + 1] = WidgetTable
    end
  end
end

function c_UMG_Common_DebugPanel:AddGraphData(GraphTable)
  if nil == GraphTable or #GraphTable < 3 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_GraphData param is not correct")
    return
  end
  local GraphData = GraphTable[3]
  local AddData = GraphTable[3]
  if #GraphData >= 1 and type(GraphData[1]) == "number" then
    AddData = {GraphData}
  end
  if self.RetTextWidgetTable then
    for i = 1, #self.RetTextWidgetTable do
      if self.RetTextWidgetTable[i].ModuleName == GraphTable[1] and self.RetTextWidgetTable[i].Title == GraphTable[2] and self.bIsShow and self.RetTextWidgetTable[i].Widget and self.RetTextWidgetTable[i].Widget:IsValid() then
        self.RetTextWidgetTable[i].Widget.AddPoints:Clear()
        for j = 1, #AddData do
          local Point = UE.FVector2f()
          Point.X = AddData[j][1]
          Point.Y = AddData[j][2]
          self.RetTextWidgetTable[i].Widget.AddPoints:Add(Point)
        end
        self.RetTextWidgetTable[i].Widget:AddPointData()
      end
    end
  end
  local MainTabTable = self:GetOrAddMainTabTable(GraphTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, GraphTable[2])
    if CurTitleTable then
      local DataTable = CurTitleTable.params.childs[2].params.data
      for i = 1, #AddData do
        DataTable[#DataTable + 1] = AddData[i]
      end
      local maxnum = CurTitleTable.params.childs[2].params.maxdatanum
      if #DataTable > maxnum * 2 then
        local new_t = {}
        for i = #DataTable - CurTitleTable.params.childs[2].params.maxdatanum + 1, #DataTable do
          new_t[#new_t + 1] = DataTable[i]
        end
        DataTable = new_t
      end
    end
  end
end

function c_UMG_Common_DebugPanel:AddMap(MapTable)
  if nil == MapTable or #MapTable < 3 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_Map param is not correct")
    return
  end
  local MainTabTable = self:GetOrAddMainTabTable(MapTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, MapTable[2])
    if CurTitleTable then
      return
    else
      local child = {
        type = "map",
        padding_left = 0,
        padding_right = 0,
        padding_top = 30,
        padding_bottom = 30,
        params = {
          minpos = MapTable[3].minpos,
          maxpos = MapTable[3].maxpos,
          callobject = MapTable[3].callobject,
          onmousedown = MapTable[3].onmousedown,
          color = MapTable[3].color or UE.FLinearColor(1, 0, 0, 1),
          points = {},
          mapsize = MapTable[3].mapsize
        }
      }
      local onpointdown
      if MapTable[3].onmousedown and MapTable[3].callobject then
        function onpointdown(ID, WorldPosition, PointColor)
          child.params.points[#child.params.points + 1] = {
            id = ID,
            
            pos = WorldPosition,
            color = PointColor
          }
          MapTable[3].onmousedown(MapTable[3].callobject, ID, WorldPosition)
        end
      end
      child.params.callobject = self
      child.params.onmousedown = onpointdown
      local WidgetTable = {
        type = "scrollbox",
        padding_top = self.DefaultTopPadding,
        title = MapTable[2],
        params = {
          orientation = "horizontal",
          thickness = {"30", "30"},
          childs = {
            {
              type = "text",
              padding_top = self.DefaultTopPadding,
              params = {
                context = MapTable[2],
                visibility = "collapsed"
              }
            },
            child
          }
        }
      }
      MainTabTable.content[#MainTabTable.content + 1] = WidgetTable
    end
  end
end

function c_UMG_Common_DebugPanel:EditMapPoint(MapTable)
  if nil == MapTable or #MapTable < 3 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_GraphData param is not correct")
    return
  end
  local PointData = MapTable[3]
  local MainTabTable = self:GetOrAddMainTabTable(MapTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, MapTable[2])
    if CurTitleTable then
      if CurTitleTable.params.childs[2].widget and CurTitleTable.params.childs[2].widget:IsValid() and self.bIsShow then
        if getmetatable(PointData.pos) == UE.FVector3D then
          CurTitleTable.params.childs[2].widget:EditMapPoint3D(PointData.id, PointData.type, PointData.pos, PointData.color)
        else
          CurTitleTable.params.childs[2].widget:EditMapPoint2D(PointData.id, PointData.type, PointData.pos, PointData.color)
        end
      end
      local PointsTable = CurTitleTable.params.childs[2].params.points
      if PointData.type == "add" then
        PointsTable[#PointsTable + 1] = {
          id = PointData.id,
          pos = PointData.pos,
          color = PointData.color or CurTitleTable.params.childs[2].params.color
        }
      elseif PointData.type == "edit" then
        for i = 1, #PointsTable do
          if PointsTable[i].id == PointData.id then
            PointsTable[i].pos = PointData.pos or PointsTable[i].pos
            PointsTable[i].color = PointData.color or PointsTable[i].color
            break
          end
        end
      elseif PointData.type == "remove" then
        for i = #PointsTable, 1, -1 do
          if PointsTable[i].id == PointData.id then
            table.remove(PointsTable, i)
            break
          end
        end
      end
    end
  end
end

function c_UMG_Common_DebugPanel:AddCheckBox(BoxTable)
  if nil == BoxTable or #BoxTable < 4 then
    _SP.Logger.LogWarn("MARCO_LABEL_LOG_CheckBox param is not correct")
    return
  end
  local MainTabTable = self:GetOrAddMainTabTable(BoxTable[1])
  if MainTabTable then
    local CurTitleTable = self:GetCurTitleTable(MainTabTable, BoxTable[2])
    if CurTitleTable then
      CurTitleTable.params.value = BoxTable[5] or false
      if CurTitleTable.widget and CurTitleTable.widget:IsValid() then
        CurTitleTable.widget.CheckBox_RecentEntry:SetIsChecked(BoxTable[5])
        local Params = CurTitleTable.params
        Params.clickcallback(Params.clickobject, BoxTable[5])
      end
    else
      local WidgetTable = {
        type = "checkbox",
        title = BoxTable[2],
        padding_top = self.DefaultTopPadding,
        savetype = "checkbox",
        params = {
          clickobject = BoxTable[3],
          clickcallback = BoxTable[4],
          context = BoxTable[2],
          value = BoxTable[5] or false
        }
      }
      local params = WidgetTable.params
      local callback = params.clickcallback
      
      function params.clickcallback(object, checked)
        params.value = checked
        if callback then
          return callback(object, checked)
        end
      end
      
      MainTabTable.content[#MainTabTable.content + 1] = WidgetTable
    end
  end
end

function c_UMG_Common_DebugPanel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Others_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Others_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Others_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Others_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FallView_MainTab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FallView_MainTab_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FallView_MainTab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FallView_MainTab_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FallView_MainTab_Simple_MyScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FallView_MainTab_Simple_MyScrollBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FallView_MainTab_Simple_MyScrollBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FallView_MainTab_Simple_MyScrollBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FallView_MainTab_Simple_MyGridPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FallView_MainTab_Simple_MyGridPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FallView_MainTab_Simple_MyGridPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FallView_MainTab_Simple_MyGridPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FallView_MainTab_Simple_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FallView_MainTab_Simple_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FallView_MainTab_Simple_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FallView_MainTab_Simple_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para1_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para1_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para2_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para2_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para2_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para3_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para3_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para3_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para4_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para4_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para4_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para4_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para4_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para4_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para5_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para5_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para5_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para5_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para5_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para5_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para6_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para6_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para6_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para6_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para6_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para6_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Save_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Save_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Save_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Save_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Save_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Load_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Load_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Load_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Load_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Load_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_Out_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_Out_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Out_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_Out_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_Out_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Close_Out_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Close_Out_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Close_Out_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Close_Out_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Close_Out_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_MinimalSummary_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MinimalSummary_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_MinimalSummary_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_MinimalSummary_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_MinimalSummary_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_Minimal_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_Minimal_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Minimal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_Minimal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_Minimal_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_Minimal_Expand_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_Minimal_Expand_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Minimal_Expand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_Minimal_Expand_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_Minimal_Expand_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_All_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_All_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_All_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_All_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Border_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Border_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Border_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Border_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_Window_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_Window_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_Window_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_Window_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ContentPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ContentPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ContentPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ContentPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScaleBox_MinimalBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScaleBox_MinimalBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScaleBox_MinimalBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScaleBox_MinimalBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_MinimalBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_MinimalBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_MinimalBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_MinimalBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_MinimalBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_MinimalBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_MinimalBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_MinimalBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_MinimalSummary_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalSummary_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalSummary_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_MinimalSummary_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalSummary_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_MinimalSummary_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    DragSurface_MinimalBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DragSurface_MinimalBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    DragSurface_MinimalBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    DragSurface_MinimalBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_MinimalRestore_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalRestore_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalRestore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_MinimalRestore_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalRestore_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_MinimalRestore_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_MinimalClose_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalClose_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalClose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_MinimalClose_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalClose_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_MinimalClose_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_Minimal_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_Minimal_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Minimal_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_Minimal_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_Minimal_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Minimal_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Minimal_Close_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Minimal_Close_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Minimal_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Minimal_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Minimal_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Minimal_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_MinimalSummary_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
  }
  local NewMetaTable = self.WidgetTable
  local MetaTable = getmetatable(self)
  if MetaTable then
    MetaTable.Super.WidgetTable = {
      maintab = {}
    }
  end
  self.WidgetTable = {
    maintab = {}
  }
  self:InitDebugModuleData()
  if MetaTable then
    local Maintabs = MetaTable.Super.WidgetTable.maintab
    for i = 1, #NewMetaTable.maintab do
      local SameName = false
      for j = 1, #Maintabs do
        if NewMetaTable.maintab[i].name == Maintabs[j].name then
          SameName = true
          break
        end
      end
      if SameName == false then
        MetaTable.Super.WidgetTable.maintab[#MetaTable.Super.WidgetTable.maintab + 1] = NewMetaTable.maintab[i]
      end
    end
  end
  self.WidgetTable = MetaTable.Super.WidgetTable
  local WidgetParserModule = self:GetOtherSubModule("WidgetParser")
  local WidgetParserSystem
  if WidgetParserModule then
    WidgetParserSystem = WidgetParserModule:GetSubModuleSystem("WidgetParserSystem")
  end
  self.PanelBaseData = {
    ButtonFuncObject = self,
    GetParamsFunc = function(...)
      return self:GetButtonParams(...)
    end
  }
  self.RetDelIDs = {}
  self.RetDelIDs_Release = {}
  self.SelectMainTabIndex = -1
  self.MainTabWidgetIndices = {}
  self.ShowMode = 1 == self.ShowMode and 1 or 0
  self.PreviousShowMode = nil
  self.MinimalWindow = DebugMinimalWindow.New(self)
  self.MenuId = 1
  self.RetDelIDs[#self.RetDelIDs + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.FallView_MainTab.BP_OnEntryInitialized, self, self.OnMainTabInitialize)
  self.RetDelIDs_Release[#self.RetDelIDs_Release + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.FallView_MainTab.BP_OnEntryReleased, self, self.OnMainTabReleased)
  local fileTable = _SP.GMSystem.gmDebugSave
  self.DebugSaveTable = fileTable or {}
  self.favoritesConfig = _SP.GMSystem.gmFavorites or {}
  self.favoritesConfig.DebugMainTab = self.favoritesConfig.DebugMainTab or {}
end

function c_UMG_Common_DebugPanel:InitDebugModuleData()
  require("Module/CommonSubModule/SubModule_GM/DebugModule/DebugAudio"):InitWidgetsData()
  require("Module/CommonSubModule/SubModule_GM/DebugModule/DebugPlotActor"):InitWidgetsData()
  require("Module/CommonSubModule/SubModule_GM/DebugModule/DebugBigWorldNPC"):InitWidgetsData()
  require("Module/CommonSubModule/SubModule_GM/DebugModule/DebugScenarioPlay"):InitWidgetsData()
end

function c_UMG_Common_DebugPanel:GetDebugMainTabFavoriteKey(mainTabData)
  if not mainTabData then
    return ""
  end
  return mainTabData.name or ""
end

function c_UMG_Common_DebugPanel:IsDebugMainTabFavorite(key)
  if not key or "" == key then
    return false
  end
  local favTable = self.favoritesConfig and self.favoritesConfig[FavoritesCategory]
  return favTable and true == favTable[key]
end

function c_UMG_Common_DebugPanel:SaveFavoritesConfig()
  _SP.GMSystem.gmFavorites = self.favoritesConfig
  _SP.FileLoaderHelper.SaveJsonFile(FavoritesJson, self.favoritesConfig, _SP.PathUtil.DirectoryType.Saved)
end

function c_UMG_Common_DebugPanel:ApplyFavoritesIcon(widget, key)
  if widget and widget.Image_Favorites then
    widget.Image_Favorites:SetVisibility(self:IsDebugMainTabFavorite(key) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_DebugPanel:ShowFavoriteToast(displayName, bFavorited)
  local popupModule = self:GetOtherSubModule("Popup")
  if not popupModule then
    return
  end
  local name = displayName or ""
  local message = bFavorited and "\229\183\178\230\148\182\232\151\143: " .. name or "\229\183\178\229\143\150\230\182\136\230\148\182\232\151\143: " .. name
  popupModule:GetSubModuleSystem("PopupSystem"):ShowToastWidget(message)
end

function c_UMG_Common_DebugPanel:ToggleDebugMainTabFavorite(key, widget, displayName)
  if not key or "" == key then
    return
  end
  local favTable = self.favoritesConfig[FavoritesCategory]
  local bFavorited = not favTable[key]
  if bFavorited then
    favTable[key] = true
  else
    favTable[key] = nil
  end
  self:SaveFavoritesConfig()
  self:ApplyFavoritesIcon(widget, key)
  self:ShowFavoriteToast(displayName, bFavorited)
end

function c_UMG_Common_DebugPanel:SortIndicesByFavorite(count, isFavoriteFn)
  local favoriteIndices = {}
  local normalIndices = {}
  for i = 1, count do
    if isFavoriteFn(i) then
      favoriteIndices[#favoriteIndices + 1] = i
    else
      normalIndices[#normalIndices + 1] = i
    end
  end
  local result = {}
  for _, index in ipairs(favoriteIndices) do
    result[#result + 1] = index
  end
  for _, index in ipairs(normalIndices) do
    result[#result + 1] = index
  end
  return result
end

function c_UMG_Common_DebugPanel:PruneInvalidDebugMainTabFavorites()
  local validKeys = {}
  for _, mainTabData in ipairs(self.WidgetTable.maintab or {}) do
    local key = self:GetDebugMainTabFavoriteKey(mainTabData)
    if "" ~= key then
      validKeys[key] = true
    end
  end
  for key in pairs(self.favoritesConfig[FavoritesCategory]) do
    if not validKeys[key] then
      self.favoritesConfig[FavoritesCategory][key] = nil
    end
  end
end

function c_UMG_Common_DebugPanel:BuildMainTabDisplayOrder()
  local mainTabList = self.WidgetTable.maintab or {}
  self.MainTabDisplayOrder = self:SortIndicesByFavorite(#mainTabList, function(menuId)
    local mainTabData = mainTabList[menuId]
    return self:IsDebugMainTabFavorite(self:GetDebugMainTabFavoriteKey(mainTabData))
  end)
end

function c_UMG_Common_DebugPanel:OnUnInitialize()
  require("Module/CommonSubModule/SubModule_GM/DebugModule/DebugScenarioPlay"):Unmount()
  DebugActionStatus.Clear(self)
  if self.MinimalWindow then
    local ok, destroyed = pcall(self.MinimalWindow.Destroy, self.MinimalWindow)
    if ok and false ~= destroyed then
      self.MinimalWindow = nil
    end
  end
  self.PreviousShowMode = nil
  if 2 == self.ShowMode then
    self.ShowMode = 0
  end
  if not self:ReleaseDynamicContent() then
    return
  end
  if self.RetDelIDs then
    local remaining = {}
    for i = 1, #self.RetDelIDs do
      if not ReleaseDelegateHandle(self.RetDelIDs[i]) then
        remaining[#remaining + 1] = self.RetDelIDs[i]
      end
    end
    self.RetDelIDs = remaining
  end
  if self.RetDelIDs_Release then
    local remaining = {}
    for i = 1, #self.RetDelIDs_Release do
      if not ReleaseDelegateHandle(self.RetDelIDs_Release[i]) then
        remaining[#remaining + 1] = self.RetDelIDs_Release[i]
      end
    end
    self.RetDelIDs_Release = remaining
  end
  local MetaTable = getmetatable(self)
  if MetaTable then
    MetaTable.Super.WidgetTable = {
      maintab = {}
    }
  end
  self.WidgetTable = {
    maintab = {}
  }
  self:InitDebugModuleData()
  local MetaTable = getmetatable(self)
  if MetaTable then
    MetaTable.Super.bIsShow = false
  end
end

function c_UMG_Common_DebugPanel:OnShow()
  self.ShowMode = 0
  self.PreviousShowMode = nil
  if self.MinimalWindow then
    self:ApplyMinimalState(false)
  end
  self.WidgetBP.CanvasPanel_Others:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  _SP.SPUtil.ShowMouseCursor(true, "GM_DebugPanel")
  SetViewportMouseCapture(self, 0 ~= self.ShowMode)
  if not self:ReleaseDynamicContent() then
    return
  end
  self.SubWidgetHandlers = {
    Click = {},
    RightClick = {}
  }
  self.SelectMainTabIndex = -1
  self.MainTabWidgetIndices = {}
  self:PruneInvalidDebugMainTabFavorites()
  self:BuildMainTabDisplayOrder()
  self.WidgetBP.FallView_MainTab:ScrollToTop()
  self.WidgetBP.FallView_MainTab:BP_SetListItems(#self.MainTabDisplayOrder)
  local MetaTable = getmetatable(self)
  if MetaTable then
    MetaTable.Super.bIsShow = true
  end
  self.bIsShow = true
end

function c_UMG_Common_DebugPanel:SetCompactWindowSize(width, height)
  if self.MinimalWindow == nil or type(width) ~= "number" or type(height) ~= "number" or width ~= width or height ~= height or width <= 0 or height <= 0 or width >= math.huge or height >= math.huge then
    return false
  end
  self.MinimalWindow:Cancel()
  self.MinimalWindow.Width, self.MinimalWindow.Height = width, height
  if 1 == self.ShowMode then
    self.MinimalWindow:Layout(true)
  end
  return true
end

function c_UMG_Common_DebugPanel:ApplyMinimalState(enabled)
  if self.MinimalWindow == nil then
    return false
  end
  if enabled and self.ParentSubModule and type(self.ParentSubModule.HideQAGMButton) == "function" then
    self.ParentSubModule:HideQAGMButton()
  end
  if enabled then
    if 2 ~= self.ShowMode then
      self.PreviousShowMode = self.ShowMode
    end
    self.ShowMode = 2
    local name = self:GetCurMainTabName() or "DEBUGGM"
    local status = self.LastResultSummary or "\229\176\177\231\187\170"
    self.MinimalWindow:Show(tostring(name) .. "  \194\183  " .. tostring(status))
  else
    if 2 == self.ShowMode then
      self.ShowMode = 1 == self.PreviousShowMode and 1 or 0
    end
    self.PreviousShowMode = nil
    self.MinimalWindow:Restore()
  end
  SetViewportMouseCapture(self, 0 ~= self.ShowMode)
  return true
end

function c_UMG_Common_DebugPanel:Button_Window_Minimal_OnButtonClicked()
  self:ApplyMinimalState(true)
  _SP.SPUtil.ShowMouseCursor(0 == self.ShowMode, "GM_DebugPanel")
  SetViewportMouseCapture(self, 0 ~= self.ShowMode, true)
end

function c_UMG_Common_DebugPanel:BindEvent_Button_Window_Minimal_OnClicked()
  return self:Button_Window_Minimal_OnButtonClicked()
end

function c_UMG_Common_DebugPanel:Button_Window_Minimal_Expand_OnButtonClicked()
  self:ApplyMinimalState(false)
  self:RefreshCurrentMainTabContent()
  _SP.SPUtil.ShowMouseCursor(0 == self.ShowMode, "GM_DebugPanel")
  SetViewportMouseCapture(self, 0 ~= self.ShowMode, true)
end

function c_UMG_Common_DebugPanel:BindEvent_Button_Window_Minimal_Expand_OnClicked()
  return self:Button_Window_Minimal_Expand_OnButtonClicked()
end

function c_UMG_Common_DebugPanel:BindEvent_Button_Window_Minimal_Close_OnClicked()
  return self:Button_Close_Out_OnButtonClicked()
end

function c_UMG_Common_DebugPanel:OnHidden()
  require("Module/CommonSubModule/SubModule_GM/DebugModule/DebugScenarioPlay"):Unmount()
  DebugActionStatus.Clear(self)
  self:ApplyMinimalState(false)
  self:ReleaseDynamicContent()
  _SP.SPUtil.ShowMouseCursor(false, "GM_DebugPanel")
  SetViewportMouseCapture(self, false)
  local MetaTable = getmetatable(self)
  if MetaTable then
    MetaTable.Super.bIsShow = false
  end
  self.bIsShow = false
  self.MainTabWidgetIndices = {}
  self.SelectedMainTabWidget = nil
  ReleaseDelegateTable(self.SubWidgetHandlers and self.SubWidgetHandlers.Click)
  ReleaseDelegateTable(self.SubWidgetHandlers and self.SubWidgetHandlers.RightClick)
  self.RetTextWidgetTable = {}
  if self.ParentSubModule and type(self.ParentSubModule.ShowQAGMButton) == "function" then
    self.ParentSubModule:ShowQAGMButton()
  end
end

function c_UMG_Common_DebugPanel:Button_Close_OnButtonClicked()
  self.ViewModel:CloseWidget("UMG_Common_DebugPanel")
  self.ViewModel:OpenWidget("UMG_Common_GMEntrance")
end

function c_UMG_Common_DebugPanel:Button_Save_OnButtonClicked()
  local MainTabName = self.WidgetTable.maintab[self.MenuId].name
  local MainTabTable = self.WidgetTable.maintab[self.MenuId]
  local ContentTable = {}
  if MainTabTable.content then
    for i = 1, #MainTabTable.content do
      local CurTitleTable = MainTabTable.content[i]
      if CurTitleTable.savetype == "combobox" then
        local Title = CurTitleTable.title
        local ComboboxWidget = CurTitleTable.params.childs[2].widget
        if ComboboxWidget and ComboboxWidget:IsValid() then
          local SelectedOption = ComboboxWidget:GetSelectedOption()
          local BoxTable = {
            MainTabName,
            Title,
            SelectedOption
          }
          ContentTable[#ContentTable + 1] = {
            Title = Title,
            SaveType = CurTitleTable.savetype,
            BoxTable = BoxTable
          }
        end
      end
      if CurTitleTable.savetype == "checkbox" then
        local Title = CurTitleTable.title
        local ComboboxWidget = CurTitleTable.widget
        if ComboboxWidget and ComboboxWidget:IsValid() then
          local SelectedOption = ComboboxWidget.CheckBox_RecentEntry:IsChecked()
          local BoxTable = {
            MainTabName,
            Title,
            "luaobject",
            "callback",
            SelectedOption
          }
          ContentTable[#ContentTable + 1] = {
            Title = Title,
            SaveType = CurTitleTable.savetype,
            BoxTable = BoxTable
          }
        end
      end
      if CurTitleTable.savetype == "inputbutton" then
        local Title = CurTitleTable.title
        local BoxTableParamsArray = {}
        for j = 2, #CurTitleTable.params.childs do
          local ChildWidget = CurTitleTable.params.childs[j].widget
          if ChildWidget and ChildWidget:IsValid() then
            local BoxTableParams = {}
            local ComboboxWidget = ChildWidget.ComboBox
            if ComboboxWidget then
              local SelectedOption = ComboboxWidget:GetSelectedOption()
              BoxTableParams = {
                index = j - 1,
                value = SelectedOption
              }
            else
              local EditWidget = ChildWidget.EditableText_Para
              if EditWidget then
                local TextStr = EditWidget:GetText()
                BoxTableParams = {
                  index = j - 1,
                  value = TextStr
                }
              end
            end
            BoxTableParamsArray[#BoxTableParamsArray + 1] = BoxTableParams
          end
        end
        local BoxTable = {
          MainTabName,
          Title,
          BoxTableParamsArray
        }
        ContentTable[#ContentTable + 1] = {
          Title = Title,
          SaveType = CurTitleTable.savetype,
          BoxTable = BoxTable
        }
      end
    end
  end
  local IsContainsMainTab = false
  for i = 1, #self.DebugSaveTable do
    if self.DebugSaveTable[i].MainTabName == MainTabName then
      self.DebugSaveTable[i].ContentTable = ContentTable
      IsContainsMainTab = true
      break
    end
  end
  if false == IsContainsMainTab then
    self.DebugSaveTable[#self.DebugSaveTable + 1] = {MainTabName = MainTabName, ContentTable = ContentTable}
  end
  _SP.FileLoaderHelper.SaveJsonFile("GM/GMDebugSave.json", self.DebugSaveTable, _SP.PathUtil.DirectoryType.Saved)
end

function c_UMG_Common_DebugPanel:Button_Load_OnButtonClicked()
  local MainTabName = self.WidgetTable.maintab[self.MenuId].name
  for i = 1, #self.DebugSaveTable do
    if self.DebugSaveTable[i].MainTabName == MainTabName then
      local ContentTable = self.DebugSaveTable[i].ContentTable
      for j = 1, #ContentTable do
        local SaveType = ContentTable[j].SaveType
        if "combobox" == SaveType then
          self:SetComboBoxValue(ContentTable[j].BoxTable)
        end
        if "inputbutton" == SaveType then
          self:EditInputButton(ContentTable[j].BoxTable)
        end
        if "checkbox" == SaveType then
          self:AddCheckBox(ContentTable[j].BoxTable)
        end
      end
      break
    end
  end
end

function c_UMG_Common_DebugPanel:GetCurMainTabName()
  if self.bIsShow == true then
    if self.WidgetTable and self.WidgetTable.maintab and self.MenuId and self.WidgetTable.maintab[self.MenuId] then
      local MainTabName = self.WidgetTable.maintab[self.MenuId].name
      return MainTabName
    end
  else
    return nil
  end
end

function c_UMG_Common_DebugPanel:OnMainTabInitialize(DeleID, Index, Widget)
  self.MainTabWidgetIndices = self.MainTabWidgetIndices or {}
  local menuId = self.MainTabDisplayOrder and self.MainTabDisplayOrder[Index + 1]
  local cached = self.MainTabWidgetIndices[Widget]
  if menuId then
    self.MainTabWidgetIndices[Widget] = {Index = Index, MenuId = menuId}
  elseif cached and cached.MenuId then
    cached.Index = Index
  else
    self.MainTabWidgetIndices[Widget] = {Index = Index, MenuId = nil}
  end
  local mainTabData = menuId and self.WidgetTable.maintab[menuId]
  if not mainTabData then
    return
  end
  self.SubWidgetHandlers.Click = self.SubWidgetHandlers.Click or {}
  self.SubWidgetHandlers.RightClick = self.SubWidgetHandlers.RightClick or {}
  if nil == self.SubWidgetHandlers.Click[Widget] then
    self.SubWidgetHandlers.Click[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Event.OnClicked, self, self.MainTabBtnClicked, Widget)
  end
  if nil == self.SubWidgetHandlers.RightClick[Widget] then
    self.SubWidgetHandlers.RightClick[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Event.OnRightClicked, self, self.MainTabRightClicked, Widget)
  end
  Widget.TextBlock_Name:SetText(mainTabData.name)
  self:ApplyFavoritesIcon(Widget, self:GetDebugMainTabFavoriteKey(mainTabData))
  if -1 ~= self.SelectMainTabIndex and self.MenuId == menuId then
    self.SelectMainTabIndex = Index
    self.SelectedMainTabWidget = Widget
    Widget.Image_Color:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Image_Color:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if -1 == self.SelectMainTabIndex and 0 == Index then
    self:MainTabBtnClicked(1, Widget)
  end
end

function c_UMG_Common_DebugPanel:OnMainTabReleased(DeleID, Index, Widget)
  self.SubWidgetHandlers.Click = self.SubWidgetHandlers.Click or {}
  self.SubWidgetHandlers.RightClick = self.SubWidgetHandlers.RightClick or {}
  if self.SubWidgetHandlers.Click[Widget] and ReleaseDelegateHandle(self.SubWidgetHandlers.Click[Widget]) then
    self.SubWidgetHandlers.Click[Widget] = nil
  end
  if self.SubWidgetHandlers.RightClick[Widget] and ReleaseDelegateHandle(self.SubWidgetHandlers.RightClick[Widget]) then
    self.SubWidgetHandlers.RightClick[Widget] = nil
  end
end

function c_UMG_Common_DebugPanel:MainTabRightClicked(DeleID, Widget)
  local displayIndex = ResolveMainTabIndex(self, Widget)
  local menuId = ResolveMainTabMenuId(self, Widget, displayIndex)
  local mainTabData = menuId and self.WidgetTable.maintab[menuId]
  if not mainTabData then
    return
  end
  local key = self:GetDebugMainTabFavoriteKey(mainTabData)
  self:ToggleDebugMainTabFavorite(key, Widget, mainTabData.name)
end

function c_UMG_Common_DebugPanel:MainTabBtnClicked(DeleID, Widget, forceRefresh)
  local Index = ResolveMainTabIndex(self, Widget)
  local menuId = ResolveMainTabMenuId(self, Widget, Index)
  if -1 ~= Index and menuId and (forceRefresh or self.SelectMainTabIndex ~= Index or self.MenuId ~= menuId) then
    local SelectWidget = self.SelectedMainTabWidget
    if not SelectWidget and self.WidgetBP.FallView_MainTab.GetEntryWidgetFromItem then
      SelectWidget = self.WidgetBP.FallView_MainTab:GetEntryWidgetFromItem(self.SelectMainTabIndex)
    end
    if SelectWidget then
      SelectWidget.Image_Color:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self.SelectMainTabIndex = Index
    self.MenuId = menuId
    self.SelectedMainTabWidget = Widget
    Widget.Image_Color:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local ScenarioPlayModule = require("Module/CommonSubModule/SubModule_GM/DebugModule/DebugScenarioPlay")
    ScenarioPlayModule:Unmount()
    if not self:ReleaseDynamicContent() then
      return
    end
    local MainTabData = self.WidgetTable.maintab[menuId]
    if MainTabData and MainTabData.customLayout == ScenarioPlayModule.CustomLayout then
      self.BindIDTable = ScenarioPlayModule:Mount(self) or {}
      return
    end
    local WidgetParserModule = self:GetOtherSubModule("WidgetParser")
    local ContentBox
    local MetaTable = getmetatable(self)
    if WidgetParserModule and MetaTable then
      DebugActionStatus.WrapTree(self, self.WidgetTable.maintab[menuId])
      self.BindIDTable, MetaTable.Super.RetTextWidgetTable, ContentBox = WidgetParserModule:ParseContentBox(MainTabData, self.PanelBaseData)
      if ContentBox then
        self.CurrentContentBox = ContentBox
        self.RetTextWidgetTable = MetaTable.Super.RetTextWidgetTable
        ContentBox:ForceVolatile(true)
        self.WidgetBP.ContentPanel:AddChild(ContentBox)
        local Slot = ContentBox.Slot
        if Slot then
          Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
          Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
        end
        if self.MinimalWindow and type(self.MinimalWindow.RefreshSlateLayout) == "function" then
          self.MinimalWindow:RefreshSlateLayout()
        end
      end
    end
  end
end

function c_UMG_Common_DebugPanel:RefreshCurrentMainTabContent()
  local panel = self.WidgetBP and self.WidgetBP.ContentPanel
  if not panel or type(panel.GetChildrenCount) ~= "function" then
    return false
  end
  local index = tonumber(self.SelectMainTabIndex) or -1
  local widget = self.SelectedMainTabWidget
  local valid = nil ~= widget
  if valid and "function" == type(widget.IsValid) then
    valid = widget:IsValid()
  end
  local list = self.WidgetBP.FallView_MainTab
  if not valid and index >= 0 and list and "function" == type(list.GetEntryWidgetFromItem) then
    widget = list:GetEntryWidgetFromItem(index)
    valid = nil ~= widget
  end
  if not valid then
    return false
  end
  local menuId = ResolveMainTabMenuId(self, widget, index)
  if not menuId then
    return false
  end
  self:MainTabBtnClicked(0, widget, true)
  return panel:GetChildrenCount() > 0
end

function c_UMG_Common_DebugPanel:ontest1btnclicked()
  return self.ParentSubModule:OpenGMPanel("UMG_Common_GMUI", "UMG_Common_DebugPanel")
end

function c_UMG_Common_DebugPanel:ontest2btnclicked(Param1)
  local Para = Param1
  return self.ParentSubModule:OpenGMPanel("UMG_Common_GMUI", "UMG_Common_DebugPanel")
end

function c_UMG_Common_DebugPanel:Button_Window_OnButtonClicked()
  _SP.SPUtil.ShowMouseCursor(true, "GM_DebugPanel")
  self.ShowMode = 0
  self.PreviousShowMode = nil
  self:ApplyMinimalState(false)
  self.WidgetBP.CanvasPanel_Others:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:RefreshCurrentMainTabContent()
end

function c_UMG_Common_DebugPanel:Button_Window_Out_OnButtonClicked()
  _SP.SPUtil.ShowMouseCursor(false, "GM_DebugPanel")
  self.ShowMode = 1
  self.PreviousShowMode = nil
  self:ApplyMinimalState(false)
  SetViewportMouseCapture(self, true, true)
  self.WidgetBP.CanvasPanel_Others:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:RefreshCurrentMainTabContent()
end

function c_UMG_Common_DebugPanel:Button_Close_Out_OnButtonClicked()
  self.ViewModel:CloseWidget("UMG_Common_DebugPanel")
  self.ViewModel:OpenWidget("UMG_Common_GMEntrance")
end

return c_UMG_Common_DebugPanel
