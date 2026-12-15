local s_BW_Detect_DetectSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TestData = {
  map_CompletedClue = {},
  map_CompletedCase = {
    [2] = 1,
    [3] = 1
  },
  map_CaseId_listGainedNode = {
    [1] = {
      1,
      3,
      4,
      5
    }
  },
  map_NewGainedCase = {
    [1] = 1
  },
  map_CompleteTarget = {}
}

function s_BW_Detect_DetectSystem:OnConstruct()
  local dbConfig = _SP.DataManager.DBConfig
  local TABLE_TYPE = dbConfig.TableType
  self.map_CompletedClue = TestData.map_CompletedClue
  self.map_OpenNodes = {}
  self.map_CompletedCase = TestData.map_CompletedCase
  self.map_CaseId_listGainedNode = {}
  self.map_NewGainedCase = TestData.map_NewGainedCase
  self.map_CompleteTarget = {}
  self.OnDetectCoreTick = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnKeyCodeMouse0Delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnDetectCaseFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_Detect_DetectSystem:OnInitialize()
end

function s_BW_Detect_DetectSystem:OnCoreTick()
  self.OnDetectCoreTick:Broadcast()
end

function s_BW_Detect_DetectSystem:ToggleDetect()
  if self.detectShow then
    if self.guideActionID and 0 ~= self.guideActionID then
      return
    end
    self:CloseDetect()
  else
    self:OpenDetect()
  end
end

function s_BW_Detect_DetectSystem:OpenDetect()
  local world = _SP.GetWorld()
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_DetectCaseMain")
  self.detectShow = true
  local taskSystem = _SP.GetSPGameSystem(UE.USPGameTaskSystem)
  if taskSystem then
    local action = taskSystem.LevelActionMap:ToTable()[26065]
    if nil ~= action and action.LevelActionState == UE.ESPGameLevelActionState.InLevelAction then
      local taskSystem = _SP.GetSPGameSystem(UE.USPGameTaskSystem)
      taskSystem:OnLevelActionEnd(26065)
      local LuaEventCenter = _SP.GetSPGameSystem(UE.ULuaEventCenter)
      LuaEventCenter:NewGuideButtonClicked(tostring(26065))
    end
  end
  _SP.WorldStateSystem:OnUISystemStart()
end

function s_BW_Detect_DetectSystem:OnKeyCodeMouse0()
  self.OnKeyCodeMouse0Delegate:Broadcast()
end

function s_BW_Detect_DetectSystem:CloseDetect()
  self.ParentSubModule:GetViewModel():CloseWidget("UMG_DetectCaseListMain")
  self.ParentSubModule:GetViewModel():CloseWidget("UMG_DetectCaseMain")
  self.detectShow = false
  _SP.WorldStateSystem:OnUISystemEnd()
end

function s_BW_Detect_DetectSystem:GetGuideLevelActionGuideButtonName()
  local mapId = {
    [260701] = {
      "Button_Clues",
      1
    },
    [260702] = {
      "Button_GainedClue1",
      2
    },
    [260703] = {
      "Button_ClickedClue1",
      3
    },
    [260704] = {
      "Button_Clues",
      4
    },
    [260705] = {
      "Button_GainedClue1",
      5
    },
    [260706] = {
      "Button_ClickedClue2",
      6
    },
    [260707] = {
      "Button_Clues",
      7
    },
    [260708] = {
      "Button_GainedClue1",
      8
    },
    [260709] = {
      "Button_ClickedClue3",
      9
    },
    [260710] = {
      "Button_Clues",
      10
    },
    [260711] = {
      "Button_GainedClue1",
      11
    },
    [260712] = {
      "Button_ClickedClue4",
      12
    },
    [260713] = {
      "Button_Close",
      13
    }
  }
  self.guideActionID = 0
  local taskSystem = _SP.GetSPGameSystem(UE.USPGameTaskSystem)
  if not taskSystem then
    return "", 0
  end
  for i, v in pairs(taskSystem.LevelActionMap:ToTable()) do
    if mapId[v.LevelActionID] and v.LevelActionState == UE.ESPGameLevelActionState.InLevelAction then
      self.guideActionID = v.LevelActionID
      return mapId[v.LevelActionID][1], v.LevelActionID, mapId[v.LevelActionID][2]
    end
  end
  return "", 0
end

function s_BW_Detect_DetectSystem:IsCaseCompleted(caseId)
  return self.map_CompletedCase[caseId or -1] ~= nil
end

function s_BW_Detect_DetectSystem:IsClueCompleted(clueId)
  return self.map_CompletedClue[clueId or -1] ~= nil
end

function s_BW_Detect_DetectSystem:GetCluePosition(clueId)
  return self.map_CompletedClue[clueId] or -1
end

function s_BW_Detect_DetectSystem:SetCurrentCaseId(caseId)
  self.CurrentCase = caseId
end

function s_BW_Detect_DetectSystem:GetCurrentCaseId()
  return self.CurrentCase or 1
end

function s_BW_Detect_DetectSystem:GetFrontNode(nodeId)
end

function s_BW_Detect_DetectSystem:GetRearTargetNodeList(nodeId)
  return {1}
end

function s_BW_Detect_DetectSystem:IsNodeComplete(nodeId)
  local node = self:GetDetectNode(nodeId)
  if node.NodeType == "PasteClue" then
    local clueId = math.ceil(tonumber(node.NodeParam))
    return self:IsClueCompleted(clueId)
  else
    return self:IsPrerequisitesNodeOpen(nodeId)
  end
end

function s_BW_Detect_DetectSystem:IsPrerequisitesNodeOpen(nodeId)
  local node = self:GetDetectNode(nodeId)
  local frontNode = math.ceil(tonumber(node.FrontNode))
  if 0 == frontNode then
    return true
  end
  return self:IsNodeComplete(frontNode)
end

function s_BW_Detect_DetectSystem:AddGainedClueNodeByCaseID(nodeId)
  local node = self:GetDetectNode(nodeId)
  if not node then
    _SP.Logger.LogError(string.format("AddGainedClueNodeByCaseID nodeID:%s not Found in table", nodeId or "nil"))
    return
  end
  local caseId = node.CaseGroup
  self.map_CaseId_listGainedNode[caseId] = self.map_CaseId_listGainedNode[caseId] or {}
  table.insert(self.map_CaseId_listGainedNode[caseId], nodeId)
  table.sort(self.map_CaseId_listGainedNode[caseId], function(a, b)
    return a < b
  end)
end

function s_BW_Detect_DetectSystem:GetGainedClueNodeByCaseID(caseId)
  return self.map_CaseId_listGainedNode[caseId or -1] or {}
end

function s_BW_Detect_DetectSystem:IsCaseNewGained(caseId)
  return self.map_NewGainedCase[caseId] ~= nil
end

function s_BW_Detect_DetectSystem:IsTargetComplete(targetId)
  return self.map_CompleteTarget[targetId] ~= nil
end

function s_BW_Detect_DetectSystem:GetDetectCaseList(checkFunc)
  local dbConfig = _SP.DataManager.DBConfig
  local tableType = dbConfig.TableType.C_DetectSystemCase
  local caseDBConfig = dbConfig[dbConfig.TableType.C_DetectSystemCase]
  checkFunc = checkFunc or function()
    return true
  end
  local caseList = {}
  local t = _SP.DataManager:GetTable(tableType)
  for i, v in pairs(t) do
    if checkFunc(v) then
      table.insert(caseList, v)
    end
  end
  return caseList
end

function s_BW_Detect_DetectSystem:GetDetectClue(clueId)
  local dbConfig = _SP.DataManager.DBConfig
  local tableType = dbConfig.TableType.C_DetectSystemClue
  local clueDBConfig = dbConfig[dbConfig.TableType.C_DetectSystemClue]
  local t = _SP.DataManager:GetTable(tableType)
  return t[clueId]
end

function s_BW_Detect_DetectSystem:GetDetectNode(nodeId)
  local dbConfig = _SP.DataManager.DBConfig
  local tableType = dbConfig.TableType.C_DetectSystemNode
  local clueDBConfig = dbConfig[dbConfig.TableType.C_DetectSystemNode]
  local t = _SP.DataManager:GetTable(tableType)
  return t[nodeId]
end

function s_BW_Detect_DetectSystem:GetDetectClueNodeList(checkFunc)
  local dbConfig = _SP.DataManager.DBConfig
  local tableType = dbConfig.TableType.C_DetectSystemNode
  local clueDBConfig = dbConfig[dbConfig.TableType.C_DetectSystemNode]
  local list = {}
  local t = _SP.DataManager:GetTable(tableType)
  for i, v in pairs(t) do
    if "PasteClue" == v[3] and checkFunc(v) then
      table.insert(list, v)
    end
  end
  return list
end

function s_BW_Detect_DetectSystem:OnUnInitialize()
end

function s_BW_Detect_DetectSystem:AddGainedClue(clueId)
end

function s_BW_Detect_DetectSystem:AddGainedClueList(clueIdList)
end

function s_BW_Detect_DetectSystem:AddCase(caseId)
end

function s_BW_Detect_DetectSystem:AddCaseList(caseIdList)
end

local function tableNum(t)
  local count = 0
  for i, v in pairs(t) do
    count = count + 1
  end
  return count
end

function s_BW_Detect_DetectSystem:AddCompleteCase_Test(nodeId, position)
  local node = self:GetDetectNode(nodeId)
  if node.NodeType == "PasteClue" then
    local caseId = 1
    local clueId = math.ceil(tonumber(node.NodeParam))
    self.map_CompletedClue[clueId] = position
    self.map_OpenNodes[nodeId] = 1
    for i, v in pairs(self.map_CaseId_listGainedNode[caseId]) do
      if v == nodeId then
        table.remove(self.map_CaseId_listGainedNode[caseId], i)
      end
    end
    if 4 == tableNum(self.map_CompletedClue) then
      self.map_CompleteTarget[caseId] = 1
      self.map_CompletedCase[caseId] = 1
      self.OnDetectCaseFinished:Broadcast(caseId)
      local LuaEventCenter = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.ULuaEventCenter.StaticClass())
      if nil == LuaEventCenter then
        _SP.Logger.LogWarn(string.format("s_BW_Detect_DetectSystem:AddCompleteCase_Test LuaEventCenter is nil"))
      else
        LuaEventCenter:DetectCastFinished(caseId)
      end
    end
  else
  end
end

return s_BW_Detect_DetectSystem
