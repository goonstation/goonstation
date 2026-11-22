/**
 * @file
 * @copyright 2024
 * @author DisturbHerb (https://github.com/DisturbHerb)
 * @license MIT
 */

// https://medium.com/comsystoreply/how-to-use-react-context-with-usestate-c8ae4fe72fb9

import { createContext, Dispatch, SetStateAction } from 'react';

interface ArticleDisplayContextValue {
  selectedArticleID: string;
  selectArticleID: Dispatch<SetStateAction<string>>;
}

export const ArticleDisplayContext = createContext<
  ArticleDisplayContextValue | undefined
>(undefined);
