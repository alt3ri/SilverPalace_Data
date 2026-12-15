local Func = require("Module.MainModule_WantedPoster.SM_WP_WantedPosterGameplay.ChallengeEndlessContent.lt_WP_WPG_EndlessStageData").Func
local c_UMG_Common_Bg = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Bg:OnInitialize()
end

function c_UMG_Common_Bg:OnUnInitialize()
end

function c_UMG_Common_Bg:OnShow()
  _SP.UIManager:SetFullExclusive(self.ControllerID, 1)
end

function c_UMG_Common_Bg:OnHidden()
  _SP.UIManager:ClearFullExclusive()
end

function c_UMG_Common_Bg:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    _SP.UIManager:ForwardUIInputEventToSDK(UIInputEvent)
  end
  return true
end

return c_UMG_Common_Bg
