'use client';
import {
  SearchDialog,
  SearchDialogClose,
  SearchDialogContent,
  SearchDialogHeader,
  SearchDialogIcon,
  SearchDialogInput,
  SearchDialogList,
  SearchDialogOverlay,
  type SharedProps,
} from 'fumadocs-ui/components/dialog/search';
import { useStaticSearch } from 'fumadocs-core/search/client';
import { useI18n } from 'fumadocs-ui/contexts/i18n';

// The site is a static export, so there is no server to answer search
// queries: the browser downloads the index baked by app/api/search/route.ts
// and searches it locally. fumadocs-ui's built-in dialog only does fetch
// search (one request per query), hence this small custom dialog.
//
// fumadocs 17 replaced useDocsSearch({ client: staticClient() }) with
// useStaticSearch(), whose return value is SearchDialog's props as-is
// (search, onSearchChange, isLoading, data, error); SearchDialogList reads
// the results from the dialog.
export default function DefaultSearchDialog(props: SharedProps) {
  const { locale } = useI18n();
  const search = useStaticSearch({ locale });

  return (
    <SearchDialog {...search} {...props}>
      <SearchDialogOverlay />
      <SearchDialogContent>
        <SearchDialogHeader>
          <SearchDialogIcon />
          <SearchDialogInput />
          <SearchDialogClose />
        </SearchDialogHeader>
        <SearchDialogList />
      </SearchDialogContent>
    </SearchDialog>
  );
}
