/**
 * @file
 * @copyright 2024
 * @author DisturbHerb (https://github.com/DisturbHerb)
 * @license MIT
 */

import { classes } from 'common/react';
import React, { useContext, useState } from 'react';
import { Box, Divider, Section, Stack, Tabs } from 'tgui-core/components';

import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import { ArticleDisplayContext } from './ArticleDisplayContext';
import { NewsreaderArticle, NewsreaderStaticData } from './type';

export const Newsreader = () => {
  const { data } = useBackend<NewsreaderStaticData>();
  const articles = data.articles || null;
  const [tab, setTab] = useState(0);

  return (
    <Window title={data.name} theme="ntos" width={600} height={600}>
      <Window.Content>
        <Tabs fluid>
          <Tabs.Tab
            selected={tab === 0}
            onClick={() => setTab(0)}
          >
            Articles
          </Tabs.Tab>
          <Tabs.Tab
            selected={tab === 1}
            onClick={() => setTab(1)}
          >
            Reports
          </Tabs.Tab>
        </Tabs>
        {tab === 0 && (
          <ArticleDisplayProvider>
          <Stack fill>
            <Stack.Item width="30%">
              <Section fill scrollable>
                <Stack vertical>
                  {Object.values(articles).map((article) => (
                    <Stack.Item key={article.id}>
                      <ArticleSelector {...article} />
                    </Stack.Item>
                  ))}
                </Stack>
              </Section>
            </Stack.Item>
            <Stack.Item grow>
              <ArticleDisplay />
            </Stack.Item>
          </Stack>
        </ArticleDisplayProvider>
        )}
        {tab === 1 && (
          <Box dangerouslySetInnerHTML={{ __html: data.reports }} />
        )}
      </Window.Content>
    </Window>
  );
};

const ArticleDisplayProvider = ({ children }) => {
  const { data } = useBackend<NewsreaderStaticData>();
  const [selectedArticleID, selectArticleID] = useState<string>(
    Object.keys(data.articles)[0],
  );
  return (
    <ArticleDisplayContext.Provider
      value={{ selectedArticleID, selectArticleID }}
    >
      {children}
    </ArticleDisplayContext.Provider>
  );
};

const useArticleDisplayContext = () => {
  const articleDisplayContext = useContext(ArticleDisplayContext);
  if (articleDisplayContext === undefined) {
    throw new Error(
      'useArticleDisplayContext must be inside a ArticleDisplayProvider',
    );
  }
  return articleDisplayContext;
};

const ArticleSelector = (props: NewsreaderArticle) => {
  const { data } = useBackend<NewsreaderStaticData>();
  const publisher = data.publishers[props.publisherID].name || 'Publisher';
  const displayTitle = props.headline;

  const { selectedArticleID, selectArticleID } = useArticleDisplayContext();
  const handleSelection = (value) => {
    selectArticleID(value);
  };

  return (
    <>
      <Stack
        vertical
        className={classes([
          'newsreader__article_selector',
          selectedArticleID === props.id &&
            'newsreader__article_selector-selected',
        ])}
        onClick={() => handleSelection(props.id)}
      >
        {!!displayTitle && (
          <Stack.Item
            bold
            style={{
              overflow: 'hidden',
              whiteSpace: 'nowrap',
              textOverflow: 'ellipsis',
            }}
          >
            {displayTitle}
          </Stack.Item>
        )}
        <Stack.Item italic>{publisher}</Stack.Item>
        <Stack.Item italic>{props.date}</Stack.Item>
      </Stack>
      <Divider />
    </>
  );
};

const ArticleDisplay = () => {
  const { data } = useBackend<NewsreaderStaticData>();
  const { selectedArticleID } = useArticleDisplayContext();

  const article = data.articles[selectedArticleID] || null;
  const publisher = data.publishers[article.publisherID] || null;

  return (
    <Section title={!!publisher && publisher.name} fill scrollable>
      {article ? (
        <Stack vertical>
          {!!publisher.body && (
            <Stack.Item>
              <Box dangerouslySetInnerHTML={{ __html: publisher.body }} />
            </Stack.Item>
          )}
          {!!article.headline && (
            <Stack.Item>
              <h3>{article.headline}</h3>
            </Stack.Item>
          )}
          {!!article.subtitle && (
            <Stack.Item italic>{article.subtitle}</Stack.Item>
          )}
          {!!article.author && (
            <Stack.Item italic>Author: {article.author}</Stack.Item>
          )}
          <Stack.Item italic>
            {article.date}
            <hr />
          </Stack.Item>
          <Stack.Item textAlign="justify">
            {!!article.censored_by && (
              <Box dangerouslySetInnerHTML={{ __html: article.censored_by }} />
            )}
            {!article.censored_by && (
              <Box dangerouslySetInnerHTML={{ __html: article.body }} />
            )}
          </Stack.Item>
        </Stack>
      ) : (
        <Stack fill align="center" justify="center">
          <Stack.Item bold>Please select an article from the left.</Stack.Item>
        </Stack>
      )}
    </Section>
  );
};
