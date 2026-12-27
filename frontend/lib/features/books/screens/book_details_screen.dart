import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/book_details_cubit.dart';
import '../cubit/book_details_state.dart';
import '../repository/books_repository.dart';

class BookDetailsScreen extends StatelessWidget {
  final int bookId;

  const BookDetailsScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          BookDetailsCubit(booksRepository: context.read<BooksRepository>())
            ..loadBookDetails(bookId),
      child: Scaffold(
        appBar: AppBar(title: const Text('Book Details')),
        body: BlocBuilder<BookDetailsCubit, BookDetailsState>(
          builder: (context, state) {
            if (state.status == BookDetailsStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.status == BookDetailsStatus.error) {
              return const Center(child: Text('Something went wrong'));
            }

            if (state.status == BookDetailsStatus.success) {
              return Center(child: Text(state.book!.title));
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
