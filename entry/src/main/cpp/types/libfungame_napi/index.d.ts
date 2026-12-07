export const supportedGames: () => string;
export const sessionCreate: (gameId: number, levelJson: string) => string;
export const sessionDispatch: (handle: number, actionJson: string) => string;
export const sessionSnapshot: (handle: number) => string;
export const sessionFinalize: (handle: number, ctxJson: string) => string;
export const sessionDestroy: (handle: number) => void;
