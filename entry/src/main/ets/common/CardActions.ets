/**
 * 服务卡片 postCardAction 的显式类型（满足 arkts-no-untyped-obj-literals）
 */
export class CardEventParams {
  event: string = '';
}

export class CardMessageAction {
  action: string = 'message';
  params: CardEventParams = new CardEventParams();
}

export class CardRouterParams {
  page: string = 'pages/Index';
}

export class CardRouterAction {
  action: string = 'router';
  bundleName: string = 'com.lvyi.travelmemory';
  abilityName: string = 'EntryAbility';
  params: CardRouterParams = new CardRouterParams();
}

export function buildMessageAction(event: string): CardMessageAction {
  const action: CardMessageAction = new CardMessageAction();
  action.action = 'message';
  action.params = new CardEventParams();
  action.params.event = event;
  return action;
}

export function buildRouterAction(page: string): CardRouterAction {
  const action: CardRouterAction = new CardRouterAction();
  action.action = 'router';
  action.bundleName = 'com.lvyi.travelmemory';
  action.abilityName = 'EntryAbility';
  action.params = new CardRouterParams();
  action.params.page = page;
  return action;
}

declare function postCardAction(component: Object, action: Object): void;

export function sendCardMessage(component: Object, event: string): void {
  postCardAction(component, buildMessageAction(event));
}

export function sendCardRouter(component: Object, page: string): void {
  postCardAction(component, buildRouterAction(page));
}
