-- Create a function to search for documents
create or replace function match_documents (
  query_embedding vector(1536), -- 1536 works for OpenAI embeddings
  match_threshold float,
  match_count int
)
returns table (
  id bigint, -- corresponds to the "id" column in the documents table
  content text,
  similarity float
)
language sql stable
as $$
  select
    documents.id,
    documents.content,
    1 - (documents.embedding <=> query_embedding) as similarity -- cosine similarity
  from documents
  where 1 - (documents.embedding <=> query_embedding) > match_threshold -- cosine similarity threshold
  order by similarity desc -- sort by cosine similarity in descending order
  limit match_count;
$$;