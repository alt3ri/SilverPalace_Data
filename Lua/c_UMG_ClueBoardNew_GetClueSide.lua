local c_UMG_ClueBoardNew_GetClueSide = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local DEFAULT_IDLE_TIME = 3
local FALLBACK_IN_ANIM_TIME = 0.3
local FALLBACK_OUT_ANIM_TIME = 0.3
local State = {
  Idle = 0,
  PlayIn = 1,
  Holding = 2,
  PlayOut = 3
}

function c_UMG_ClueBoardNew_GetClueSide:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CaseStaticText_Clue = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClueName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Clue_Vis = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingValue("Clue_Vis", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingLocalizedText("CaseStaticText_Clue", 1755100021)
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self._PendingList = {}
  self._bDisplaying = false
  self._State = State.Idle
  self._StateElapsed = 0
  self._StateDuration = 0
  self._TickHandle = nil
  self._CurInfo = nil
  if self.WidgetBP and self.WidgetBP.SetVisibility then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP and self.WidgetBP.UMG_InputPrompt_Text then
    self.WidgetBP.UMG_InputPrompt_Text:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ClueBoardNew_GetClueSide:OnUnInitialize()
  self:_StopTick()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
  self._PendingList = {}
  self._bDisplaying = false
  self._State = State.Idle
  self._CurInfo = nil
end

function c_UMG_ClueBoardNew_GetClueSide:OnShow()
end

function c_UMG_ClueBoardNew_GetClueSide:OnHidden()
end

function c_UMG_ClueBoardNew_GetClueSide:ShowClueTip(InfoOrList)
  if type(InfoOrList) ~= "table" then
    return
  end
  if InfoOrList.id ~= nil then
    self._PendingList[#self._PendingList + 1] = InfoOrList
  else
    for _, EachInfo in pairs(InfoOrList) do
      if type(EachInfo) == "table" and EachInfo.id ~= nil then
        self._PendingList[#self._PendingList + 1] = EachInfo
      end
    end
  end
  if not self._bDisplaying then
    self:_TryShowNext()
  end
end

function c_UMG_ClueBoardNew_GetClueSide:_TryShowNext()
  if 0 == #self._PendingList then
    self._bDisplaying = false
    self._State = State.Idle
    self:_StopTick()
    return
  end
  local TipInfo = table.remove(self._PendingList, 1)
  self._bDisplaying = true
  local ClueCfgMap = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseClueUITable)
  local CardData = ClueCfgMap and ClueCfgMap[TipInfo.id]
  if not CardData then
    _SP.Logger.LogWarn("[CBN_GetClueSide] _TryShowNext: clue id=%s not in C_CaseClueUITable, skip", tostring(TipInfo.id))
    self:_OnDisplayEnd()
    return
  end
  self._CurInfo = {
    ItemID = CardData.ID,
    Name = CardData.CardNameID,
    Path = CardData.CardImagePath
  }
  if not self.IconLoad then
    _SP.Logger.LogWarn("[CBN_GetClueSide] _TryShowNext: IconLoad missing")
    self:_OnDisplayEnd()
    return
  end
  self.IconLoad:LoadIcon(CardData.CardImagePath, self, self._OnImageLoaded)
end

function c_UMG_ClueBoardNew_GetClueSide:_OnImageLoaded(Image)
  if not self._CurInfo then
    return
  end
  self._CurInfo.Image = Image
  self:SetWidgetLuaBindingLocalizedText("ClueName", self._CurInfo.Name)
  self:SetWidgetLuaBindingValue("Clue_Vis", UE.ESlateVisibility.SelfHitTestInvisible)
  if self.WidgetBP and self.WidgetBP.Image_Cule and Image then
    self.WidgetBP.Image_Cule:SetBrushFromTexture(Image)
  end
  if self.WidgetBP and self.WidgetBP.SetVisibility then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:_EnterPlayIn()
end

function c_UMG_ClueBoardNew_GetClueSide:_GetAnim(animName)
  if self.WidgetBP and self.WidgetBP[animName] then
    return self.WidgetBP[animName]
  end
  return nil
end

function c_UMG_ClueBoardNew_GetClueSide:_GetAnimDuration(anim, fallback)
  if anim and anim.GetEndTime then
    local ok, dur = pcall(anim.GetEndTime, anim)
    if ok and type(dur) == "number" and dur > 0 then
      return dur
    end
  end
  return fallback
end

function c_UMG_ClueBoardNew_GetClueSide:_EnterPlayIn()
  local anim = self:_GetAnim("Common_In")
  if anim and self.WidgetBP.PlayAnimation then
    self.WidgetBP:PlayAnimation(anim)
    self._State = State.PlayIn
    self._StateElapsed = 0
    self._StateDuration = self:_GetAnimDuration(anim, FALLBACK_IN_ANIM_TIME)
    self:_StartTick()
  else
    self:_EnterHolding()
  end
end

function c_UMG_ClueBoardNew_GetClueSide:_EnterHolding()
  self._State = State.Holding
  self._StateElapsed = 0
  self._StateDuration = DEFAULT_IDLE_TIME
  self:_StartTick()
end

function c_UMG_ClueBoardNew_GetClueSide:_EnterPlayOut()
  local anim = self:_GetAnim("Common_Out")
  if anim and self.WidgetBP.PlayAnimation then
    self.WidgetBP:PlayAnimation(anim)
    self._State = State.PlayOut
    self._StateElapsed = 0
    self._StateDuration = self:_GetAnimDuration(anim, FALLBACK_OUT_ANIM_TIME)
    self:_StartTick()
  else
    self:_EnterCollapsed()
  end
end

function c_UMG_ClueBoardNew_GetClueSide:_EnterCollapsed()
  if self.WidgetBP and self.WidgetBP.SetVisibility then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self:SetWidgetLuaBindingValue("Clue_Vis", UE.ESlateVisibility.Collapsed)
  self:_OnDisplayEnd()
end

function c_UMG_ClueBoardNew_GetClueSide:_OnTick(DeltaTime)
  if self._State == State.Idle then
    self:_StopTick()
    return
  end
  self._StateElapsed = self._StateElapsed + (DeltaTime or 0)
  if self._StateElapsed < self._StateDuration then
    return
  end
  if self._State == State.PlayIn then
    self:_EnterHolding()
  elseif self._State == State.Holding then
    self:_EnterPlayOut()
  elseif self._State == State.PlayOut then
    self:_EnterCollapsed()
  end
end

function c_UMG_ClueBoardNew_GetClueSide:_OnDisplayEnd()
  self:_StopTick()
  self._State = State.Idle
  self._StateElapsed = 0
  self._CurInfo = nil
  self:_TryShowNext()
end

function c_UMG_ClueBoardNew_GetClueSide:_StartTick()
  if self._TickHandle ~= nil then
    return
  end
  if _SP.LuaCoreTicker and _SP.LuaCoreTicker.RegisterLuaCoreTick then
    self._TickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnTick)
  end
end

function c_UMG_ClueBoardNew_GetClueSide:_StopTick()
  if self._TickHandle ~= nil and _SP.LuaCoreTicker and _SP.LuaCoreTicker.UnRegisterLuaCoreTick then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._TickHandle)
  end
  self._TickHandle = nil
end

return c_UMG_ClueBoardNew_GetClueSide
