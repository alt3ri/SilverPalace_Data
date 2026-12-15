local M = {}
local TIPS_WIDGET_NAME = "UMG_ClueBoardNew_GetClueSide"
local TIPS_WIDGET_PATH = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_ItemsidePanel/UMG_GetClueSide.UMG_GetClueSide_C"
local TIPS_WIDGET_LUAFILE = "Module/CommonSubModule/SubModule_ClueBoardNew/Controller/c_UMG_ClueBoardNew_GetClueSide"

function M.EnsureTipsMounted(panel, cb)
  local slot = panel.WidgetBP and panel.WidgetBP.Slot_Tips
  if not slot then
    _SP.Logger.LogWarn("[CBN_TipsMount] EnsureTipsMounted: Slot_Tips missing on Panel")
    if cb then
      cb(nil)
    end
    return
  end
  if panel._TipsWidgetBP then
    if cb then
      cb(panel._TipsWidgetBP)
    end
    return
  end
  local existingCtrl = panel.ViewModel:GetWidgetLuaObject(TIPS_WIDGET_NAME)
  if existingCtrl and existingCtrl.WidgetBP then
    local childCount = slot.GetChildrenCount and slot:GetChildrenCount() or 0
    if 0 == childCount then
      slot:AddChild(existingCtrl.WidgetBP)
    end
    existingCtrl.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    panel._TipsWidgetBP = existingCtrl.WidgetBP
    panel._TipsMounted = true
    if cb then
      cb(panel._TipsWidgetBP)
    end
    return
  end
  if panel._TipsMountPendingCb then
    local prev = panel._TipsMountPendingCb
    
    function panel._TipsMountPendingCb(widgetBP)
      if prev then
        prev(widgetBP)
      end
      if cb then
        cb(widgetBP)
      end
    end
    
    return
  end
  panel._TipsMountPendingCb = cb
  local WidgetList = {
    {
      WidgetName = TIPS_WIDGET_NAME,
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = TIPS_WIDGET_PATH,
      ZOrder = 0,
      LuaFile = TIPS_WIDGET_LUAFILE
    }
  }
  local UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetList, panel.ParentSubModule, TIPS_WIDGET_NAME)
  UILoadHandle:UnBindWidgetCreatedEvent()
  UILoadHandle:BindWidgetCreatedEvent(panel, panel._OnTipsWidgetCreated, WidgetList)
  UILoadHandle:LoadWidget()
  UILoadHandle:CreateWidget()
end

function M.OnTipsWidgetCreated(panel, _, WidgetList)
  local WidgetName = WidgetList[1].WidgetName
  local ctrl = panel.ViewModel:GetWidgetLuaObject(WidgetName)
  local slot = panel.WidgetBP and panel.WidgetBP.Slot_Tips
  if ctrl and ctrl.WidgetBP and slot then
    local childCount = slot.GetChildrenCount and slot:GetChildrenCount() or 0
    if 0 == childCount then
      slot:AddChild(ctrl.WidgetBP)
    end
    ctrl.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    panel._TipsWidgetBP = ctrl.WidgetBP
    panel._TipsMounted = true
  end
  local pending = panel._TipsMountPendingCb
  panel._TipsMountPendingCb = nil
  if pending then
    pending(panel._TipsWidgetBP)
  end
end

function M.OnGetClueSideArrived(panel, InfoList)
  if type(InfoList) ~= "table" or next(InfoList) == nil then
    _SP.Logger.LogWarn("[CBN_TipsMount] OnGetClueSideArrived: empty InfoList, skip")
    return
  end
  M.EnsureTipsMounted(panel, function(_widgetBP)
    local tipsCtrl = panel.ViewModel:GetWidgetLuaObject(TIPS_WIDGET_NAME)
    if tipsCtrl and tipsCtrl.ShowClueTip then
      tipsCtrl:ShowClueTip(InfoList)
    else
      _SP.Logger.LogWarn("[CBN_TipsMount] OnGetClueSideArrived: tipsCtrl missing or no ShowClueTip method")
    end
  end)
end

return M
