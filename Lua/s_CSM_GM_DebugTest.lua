local s_CSM_GM_DebugTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GM_DebugTest:OnConstruct()
end

function s_CSM_GM_DebugTest:OnInitialize()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  local current_time = os.date("%Y-%m-%d %H:%M:%S")
  local CharacterPos = _SP.BaseType.FVector:new(1, 1, 3)
  self.x = 0.1
  self.y = 10
  local ComboboxData1 = {
    type = "combobox",
    elements = {
      "c1",
      "c2",
      "c3"
    },
    object = self,
    callback = self.OnInputComboBoxSelectedChanged,
    value = "c2",
    searchbox = true
  }
  local ComboboxData2 = {
    type = "combobox",
    elements = {
      "L1",
      "L2",
      "L3"
    }
  }
  local InputData = {
    type = "input",
    hinttext = "input hinttext here",
    width = 200,
    value = "default"
  }
  local SpawnTable = {
    "TestModule",
    "TestInputButton",
    self,
    self.OnInputButtonClick,
    {
      ComboboxData1,
      ComboboxData2,
      InputData
    }
  }
  local boxcontent = {
    "PrintLog1",
    "PrintLog2",
    "PrintLog3",
    "PrintLog4",
    "PrintLog5",
    "PrintLog6",
    "PrintLog7",
    "PrintLog8",
    "PrintLog9"
  }
  local wrapboxinfo = {
    type = "wrapbox",
    orientation = "horizontal",
    content = boxcontent
  }
  local mapinfo = {
    minpos = UE.FVector2D(-555, -131),
    maxpos = UE.FVector2D(888, 777),
    callobject = self,
    onmousedown = self.OnMouseDown,
    color = UE.FLinearColor(0, 0, 0, 1),
    mapsize = UE.FVector2D(1560, 1000)
  }
  local addpoint = {
    id = 10,
    type = "add",
    pos = UE.FVector2D(200, 300)
  }
  local addpoint2 = {
    id = 11,
    type = "add",
    pos = UE.FVector2D(400, 500)
  }
end

function s_CSM_GM_DebugTest:TestCheckbox(state)
  if true == state then
    _SP.Logger.Log("s_CSM_GM_DebugTest : Checkbox state is true")
  elseif false == state then
    _SP.Logger.Log("s_CSM_GM_DebugTest : Checkbox state is false")
  end
end

function s_CSM_GM_DebugTest:OnMouseDown(id, pos, color)
  local editpoint = {
    id = 11,
    type = "edit",
    pos = UE.FVector2D(600, 700),
    color = UE.FLinearColor(1, 0, 0, 1)
  }
  local removepoint = {id = 10, type = "remove"}
  _SP.Logger.LogWarn("This is Debug test log OnMouseDown" .. "--" .. id .. "--")
end

function s_CSM_GM_DebugTest:OnCoreTick(DeltaTime)
  local current_time = os.date("%Y-%m-%d %H:%M:%S")
  if self.x < 100 then
    self.x = 0.1 + self.x
    self.y = math.random(30)
  end
end

function s_CSM_GM_DebugTest:PrintLog()
  _SP.Logger.LogWarn("This is Debug test log")
  local Text = _SP.RichTextUtil.TryRichTextConversation("<Time d=31 h=23 m=59 s=58></Time>")
  local CancelText = _SP.RichTextUtil.TryRichTextConversation("<Address 1010500102|1010500111|1010500113|{23}1010500125></Address>")
  local BlanklText = _SP.RichTextUtil.TryRichTextConversation("<Blank>")
end

function s_CSM_GM_DebugTest:ChangeCharacterPos(x, y, z)
  local CharacterPos = _SP.BaseType.FVector:new(x, y, z)
end

function s_CSM_GM_DebugTest:OnComboBoxSelectedChanged(element, index)
  _SP.Logger.LogWarn("This is Debug test log OnComboBoxSelectedChanged" .. "--" .. element .. "--" .. index)
end

function s_CSM_GM_DebugTest:OnInputComboBoxSelectedChanged(element, index)
  _SP.Logger.LogWarn("This is Debug test log OnInputComboBoxSelectedChanged" .. "--" .. element)
  local SpawnTable = {
    "TestModule",
    "TestInputButton",
    {
      {
        index = 2,
        elements = {"L4", "L5"}
      },
      {index = 3, value = "NewValue"}
    }
  }
end

function s_CSM_GM_DebugTest:OnInputButtonClick(element1, element2, element3)
  _SP.Logger.LogWarn("This is Debug test log InputButtonClick" .. "--" .. element1 .. "--" .. element2 .. "--" .. element3)
  local ComboboxData2 = {
    index = 1,
    elements = {}
  }
  local EditTable = {
    "TestModule",
    "TestInputButton",
    {ComboboxData2}
  }
end

function s_CSM_GM_DebugTest:OnUnInitialize()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
end

return s_CSM_GM_DebugTest
