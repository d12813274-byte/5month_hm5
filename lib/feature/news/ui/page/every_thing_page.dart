import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter5_hm1/core/di/service_locator.dart';
import 'package:flutter5_hm1/feature/news/ui/bloc/news_bloc.dart';
import 'package:flutter5_hm1/feature/news/ui/page/news_details_page.dart';
import 'package:flutter5_hm1/feature/news/ui/widgets/news_search_bar.dart';
import 'package:flutter5_hm1/feature/news/ui/widgets/news_tile.dart';

class EveryThingPage extends StatefulWidget {
  const EveryThingPage({super.key});

  @override
  State<EveryThingPage> createState() => _EveryThingPageState();
}

class _EveryThingPageState extends State<EveryThingPage> {
  final NewsBloc _newsBloc = getIt<NewsBloc>();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _newsBloc.add(LoadNewsEvent());
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // До конца списка осталось меньше 200 пикселей: грузим следующую страницу.
    if (_scrollController.position.extentAfter < 200) {
      _newsBloc.add(LoadMoreNewsEvent());
    }
  }

  @override
  void dispose() {
    _newsBloc.close();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    _newsBloc.add(SearchNewsEvent(query: _searchController.text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        title: const Text('Everything'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
      ),
      body: Column(
        children: [
          NewsSearchBar(
            controller: _searchController,
            onSearch: _search,
          ),
          Expanded(
            child: BlocBuilder<NewsBloc, NewsState>(
              bloc: _newsBloc,
              builder: (context, state) {
                if (state is NewsLoading) {
                  return const Center(child: CircularProgressIndicator.adaptive());
                }
                if (state is NewsError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.message,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 16, color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _search,
                            child: const Text('Повторить'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (state is NewsLoaded) {
                  if (state.articles.isEmpty) {
                    return const Center(child: Text('Ничего не найдено'));
                  }
                  return RefreshIndicator(
                    onRefresh: () async {
                      _newsBloc.add(SearchNewsEvent(query: _searchController.text));
                    },
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount:
                          state.articles.length + (state.isLoadingMore ? 1 : 0),
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        if (index == state.articles.length) {
                          return const Center(
                            child: CircularProgressIndicator.adaptive(),
                          );
                        }
                        final article = state.articles[index];
                        return NewsTile(
                          article: article,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => NewsDetailsPage(article: article),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}